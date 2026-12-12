using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using Smile.Infrastructure;
using Smile.Models;
using Smile.ViewModels;

namespace Smile.Controllers
{
    /// <summary>
    /// 揪團點餐：團主開團 → 把 /g/{code} 傳到群組 → 大家各自點（不用註冊）→ 團主看彙總、結單、打給店家。
    /// 平台不經手金流，頁面只顯示每個人該付多少。
    /// </summary>
    public class GroupOrdersController : BaseController
    {
        private const string KeyCookie = "go_key";
        private static readonly int[] DeadlineChoices = { 15, 30, 45, 60, 90, 120 };

        // ===== 開團 =====
        [Authorize]
        public ActionResult Create(int storeId)
        {
            var store = FindOrderableStore(storeId);
            if (store == null) return HttpNotFound();
            ViewBag.Store = store;
            ViewBag.Choices = DeadlineChoices;
            ViewBag.Title = "揪團點餐";
            return View(new GroupOrder { StoreId = store.Id, Title = store.Name + " 揪團" });
        }

        [Authorize, HttpPost, ValidateAntiForgeryToken]
        public ActionResult Create(int storeId, string title, string note, int minutes = 30)
        {
            var store = FindOrderableStore(storeId);
            if (store == null) return HttpNotFound();
            title = (title ?? "").Trim();
            note = (note ?? "").Trim();
            if (title.Length == 0) ModelState.AddModelError("Title", "請輸入揪團名稱");
            if (title.Length > 40) ModelState.AddModelError("Title", "揪團名稱最多 40 個字");
            if (note.Length > 100) ModelState.AddModelError("Note", "備註最多 100 個字");
            if (!DeadlineChoices.Contains(minutes)) minutes = 30;
            if (!ModelState.IsValid)
            {
                ViewBag.Store = store;
                ViewBag.Choices = DeadlineChoices;
                ViewBag.Title = "揪團點餐";
                return View(new GroupOrder { StoreId = store.Id, Title = title, Note = note });
            }

            string code;
            do { code = Security.NewInviteCode(); } while (db.GroupOrders.Any(g => g.Code == code));
            var now = DateTime.Now;
            db.GroupOrders.Add(new GroupOrder
            {
                Code = code,
                StoreId = store.Id,
                CreatorId = CurrentUserId.Value,
                Title = title,
                Note = note.Length == 0 ? null : note,
                Deadline = now.AddMinutes(minutes),
                CreatedAt = now
            });
            db.SaveChanges();
            Flash("揪團開好了！按「傳到群組」把連結分享出去，大家就能自己點");
            return RedirectToAction("Show", new { code });
        }

        // ===== 揪團頁：/g/{code} =====
        public ActionResult Show(string code)
        {
            var vm = Load(code);
            if (vm == null) return HttpNotFound();
            ViewBag.Title = vm.Order.Title;
            ViewBag.Description = "「" + vm.Order.Store.Name + "」揪團中，" + Clock.ToTaipei(vm.Order.Deadline).ToString("HH:mm") + " 前點連結選你要吃的，不用註冊。";
            return View(vm);
        }

        /// <summary>每 20 秒重新整理「大家點了什麼」</summary>
        [OutputCache(NoStore = true, Duration = 0, VaryByParam = "*")]
        public ActionResult Board(string code)
        {
            var vm = Load(code);
            if (vm == null) return HttpNotFound();
            return PartialView("_Board", vm);
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Add(string code, string participantName, string note, FormCollection form)
        {
            var order = db.GroupOrders.Include(g => g.Store).FirstOrDefault(g => g.Code == code);
            if (order == null) return HttpNotFound();
            if (!order.IsOpen)
            {
                Flash("這團已經結單了，沒辦法再點", "warning");
                return RedirectToAction("Show", new { code });
            }
            participantName = (participantName ?? "").Trim();
            note = (note ?? "").Trim();
            if (participantName.Length == 0 || participantName.Length > 20)
            {
                Flash("請輸入你的名字（20 字以內），團主才知道是誰點的", "warning");
                return RedirectToAction("Show", new { code });
            }
            if (note.Length > 50) note = note.Substring(0, 50);

            var products = db.Products.Where(p => p.StoreId == order.StoreId && p.IsAvailable).ToList();
            var key = EnsureKey();
            var now = DateTime.Now;
            var added = 0;
            foreach (var p in products)
            {
                int qty;
                if (!int.TryParse(form["qty_" + p.Id], out qty) || qty <= 0) continue;
                if (qty > 20) qty = 20;
                db.GroupOrderItems.Add(new GroupOrderItem
                {
                    GroupOrderId = order.Id,
                    ParticipantName = participantName,
                    ParticipantKey = key,
                    ProductId = p.Id,
                    ProductName = p.Name.Length > 50 ? p.Name.Substring(0, 50) : p.Name,
                    UnitPrice = p.Price,
                    Quantity = qty,
                    Note = note.Length == 0 ? null : note,
                    CreatedAt = now
                });
                added += qty;
            }
            if (added == 0)
            {
                Flash("還沒選任何品項，按「＋」選好再送出", "warning");
                return RedirectToAction("Show", new { code });
            }
            db.SaveChanges();
            Flash("已加入 " + added + " 份，團主會一起訂");
            return Redirect(Url.Action("Show", new { code }) + "#mine");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult RemoveItem(string code, int id)
        {
            var item = db.GroupOrderItems.Include(i => i.GroupOrder).FirstOrDefault(i => i.Id == id && i.GroupOrder.Code == code);
            if (item == null) return HttpNotFound();
            var isCreator = CurrentUserId == item.GroupOrder.CreatorId;
            var isMine = item.ParticipantKey == ReadKey();
            // 本人在結單前可以刪；團主隨時可以刪（例如有人點錯）
            if (!isCreator && !(isMine && item.GroupOrder.IsOpen))
            {
                Flash("只能刪除自己點的，而且要在結單前", "warning");
                return RedirectToAction("Show", new { code });
            }
            db.GroupOrderItems.Remove(item);
            db.SaveChanges();
            Flash("已刪除「" + item.ProductName + "」");
            return Redirect(Url.Action("Show", new { code }) + (isMine ? "#mine" : "#board"));
        }

        [Authorize, HttpPost, ValidateAntiForgeryToken]
        public ActionResult Close(string code)
        {
            var order = OwnedOrder(code);
            if (order == null) return HttpNotFound();
            order.IsClosed = true;
            db.SaveChanges();
            Flash("已結單，下面的彙總可以直接念給店家或貼到群組");
            return Redirect(Url.Action("Show", new { code }) + "#board");
        }

        /// <summary>結單後又有人想加：重新開放 30 分鐘</summary>
        [Authorize, HttpPost, ValidateAntiForgeryToken]
        public ActionResult Reopen(string code)
        {
            var order = OwnedOrder(code);
            if (order == null) return HttpNotFound();
            order.IsClosed = false;
            var later = DateTime.Now.AddMinutes(30);
            if (order.Deadline < later) order.Deadline = later;
            db.SaveChanges();
            Flash("已重新開放到 " + Clock.ToTaipei(order.Deadline).ToString("HH:mm"));
            return RedirectToAction("Show", new { code });
        }

        // ===== 我開的揪團 =====
        [Authorize]
        public ActionResult Mine()
        {
            var uid = CurrentUserId.Value;
            var orders = db.GroupOrders.Include(g => g.Store).Include(g => g.Items)
                .Where(g => g.CreatorId == uid).OrderByDescending(g => g.CreatedAt).Take(30).ToList();
            ViewBag.Title = "我的揪團";
            return View(orders.Select(g => new GroupOrderListItem
            {
                Order = g,
                People = g.Items.Select(i => i.ParticipantKey + "|" + i.ParticipantName).Distinct().Count(),
                Quantity = g.Items.Sum(i => i.Quantity),
                Amount = g.Items.Sum(i => i.Quantity * i.UnitPrice)
            }).ToList());
        }

        // ===== 共用 =====
        private Store FindOrderableStore(int storeId)
        {
            var store = db.Stores.Include(s => s.Category).FirstOrDefault(s => s.Id == storeId && s.Status == StoreStatus.Approved);
            if (store == null || !db.Products.Any(p => p.StoreId == store.Id && p.IsAvailable)) return null;
            return store;
        }

        private GroupOrder OwnedOrder(string code)
        {
            var uid = CurrentUserId;
            return db.GroupOrders.FirstOrDefault(g => g.Code == code && g.CreatorId == uid);
        }

        private GroupOrderViewModel Load(string code)
        {
            if (string.IsNullOrEmpty(code)) return null;
            var order = db.GroupOrders.Include(g => g.Store.Category).Include(g => g.Creator).FirstOrDefault(g => g.Code == code);
            if (order == null) return null;
            var items = db.GroupOrderItems.Where(i => i.GroupOrderId == order.Id).OrderBy(i => i.CreatedAt).ToList();
            var key = EnsureKey();
            var mine = items.Where(i => i.ParticipantKey == key).OrderByDescending(i => i.CreatedAt).FirstOrDefault();
            return new GroupOrderViewModel
            {
                Order = order,
                Products = db.Products.Where(p => p.StoreId == order.StoreId && p.IsAvailable).OrderBy(p => p.Id).ToList(),
                Items = items,
                MyKey = key,
                MyName = mine != null ? mine.ParticipantName : null,
                IsCreator = CurrentUserId == order.CreatorId,
                ShareUrl = Url.Action("Show", "GroupOrders", new { code = order.Code }, Request.Url.Scheme)
            };
        }

        private string ReadKey()
        {
            var c = Request.Cookies[KeyCookie];
            return c != null && c.Value != null && c.Value.Length == 32 ? c.Value : null;
        }

        /// <summary>每個瀏覽器一組隨機識別碼，用來辨認「我點的」；不需要登入</summary>
        private string EnsureKey()
        {
            var key = ReadKey();
            if (key != null) return key;
            key = Security.NewShareToken();
            Response.Cookies.Add(new HttpCookie(KeyCookie, key)
            {
                HttpOnly = true,
                Secure = Request.IsSecureConnection,
                Expires = DateTime.Now.AddDays(60),
                Path = "/"
            });
            return key;
        }
    }
}

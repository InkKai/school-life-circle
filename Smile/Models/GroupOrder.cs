using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Smile.Models
{
    /// <summary>
    /// 揪團點餐：團主開一團、把連結傳到群組，大家點連結各自選要吃什麼（不用註冊），
    /// 最後團主看彙總打電話給店家。平台不經手金流，錢由大家自己付給團主或店家。
    /// </summary>
    public class GroupOrder
    {
        public int Id { get; set; }

        /// <summary>分享連結上的代碼：/g/{Code}</summary>
        [Required, StringLength(12)]
        [Index(IsUnique = true)]
        public string Code { get; set; }

        public int StoreId { get; set; }
        public virtual Store Store { get; set; }

        /// <summary>團主（開團要登入）</summary>
        public int CreatorId { get; set; }
        public virtual User Creator { get; set; }

        [Required(ErrorMessage = "請輸入揪團名稱"), StringLength(40)]
        [Display(Name = "揪團名稱")]
        public string Title { get; set; }

        [StringLength(100)]
        [Display(Name = "取餐地點與備註")]
        public string Note { get; set; }

        [Display(Name = "結單時間")]
        public DateTime Deadline { get; set; }

        /// <summary>團主按了「結單」</summary>
        public bool IsClosed { get; set; }

        public DateTime CreatedAt { get; set; }

        public virtual ICollection<GroupOrderItem> Items { get; set; }

        /// <summary>還能不能點：沒結單、也還沒到結單時間</summary>
        [NotMapped]
        public bool IsOpen { get { return !IsClosed && DateTime.Now < Deadline; } }
    }

    /// <summary>揪團裡某個人點的一個品項</summary>
    public class GroupOrderItem
    {
        public int Id { get; set; }

        public int GroupOrderId { get; set; }
        public virtual GroupOrder GroupOrder { get; set; }

        [Required, StringLength(20)]
        [Display(Name = "名字")]
        public string ParticipantName { get; set; }

        /// <summary>點餐的人的瀏覽器識別碼（存在 Cookie），用來讓本人修改、刪除自己點的</summary>
        [Required, StringLength(32)]
        public string ParticipantKey { get; set; }

        /// <summary>點的是菜單上的哪個品項；店家之後刪掉品項時保留下面的名稱與價格</summary>
        public int? ProductId { get; set; }
        public virtual Product Product { get; set; }

        [Required, StringLength(50)]
        public string ProductName { get; set; }

        /// <summary>點餐當下的價格</summary>
        public int UnitPrice { get; set; }

        [Range(1, 20)]
        public int Quantity { get; set; }

        [StringLength(50)]
        [Display(Name = "備註")]
        public string Note { get; set; }

        public DateTime CreatedAt { get; set; }
    }
}

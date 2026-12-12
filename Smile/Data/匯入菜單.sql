-- 學區生活圈：匯入店家菜單（由 Smile/App_Data/menus.json 產生）
-- 用法：Azure 入口網站 → SmileDb → 查詢編輯器 → 貼上整份 → 執行。
-- 可以重複執行：已存在的店家不會重建，同名商品不會重複加入。
SET NOCOUNT ON;
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @cat INT = (SELECT Id FROM [StoreCategory] WHERE Name = N'餐飲');
DECLARE @owner INT = (SELECT TOP 1 Id FROM [User] WHERE Role = N'Admin' ORDER BY Id);
IF @cat IS NULL OR @owner IS NULL THROW 50000, N'找不到「餐飲」分類或管理者帳號，請確認資料庫已初始化', 1;
DECLARE @sid INT;

-- 茶罐子
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'茶罐子' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'茶罐子', N'菜單製表日 2024.12.27；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區新北里育才街8之2號', N'04-22231883', NULL, 24.149706, 120.684874, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'三菜飯便當', 55, N'便當'),
    (N'四菜飯便當', 65, N'便當'),
    (N'滷肉飯便當', 70, N'便當'),
    (N'香腸便當', 80, N'便當'),
    (N'雞肉飯便當', 85, N'便當；雞肉絲'),
    (N'炸豬排便當', 85, N'便當'),
    (N'炸蝦捲便當', 85, N'便當；三條'),
    (N'鮮蔥油雞肉便當', 90, N'便當；去骨雞腿肉'),
    (N'雞油飯便當', 90, N'便當；特價；雞肉加滷肉'),
    (N'雙拼便當', 95, N'便當；特價；豬排加香腸'),
    (N'大滷雞腿飯便當', 110, N'便當')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 老爸的牛肉麵
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'老爸的牛肉麵' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'老爸的牛肉麵', N'無外送，可先來電預訂；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區錦平里三民路三段119-1號', N'0931-036824', N'週一～五 11:30–18:30；週六日及國定假日休息', 24.148072, 120.683085, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'牛肉麵', 120, N'麵類'),
    (N'牛肉湯麵', 80, N'麵類'),
    (N'牛肉湯麵+燙青菜', 100, N'麵類'),
    (N'牛肉拌麵+排骨湯', 120, N'麵類'),
    (N'炸醬麵', 50, N'麵類'),
    (N'炸醬麵+排骨湯', 60, N'麵類'),
    (N'肉燥麵', 50, N'麵類'),
    (N'肉燥麵+排骨湯', 60, N'麵類'),
    (N'咖哩拌麵', 50, N'麵類'),
    (N'咖哩拌麵+排骨湯', 60, N'麵類'),
    (N'牛肉拌飯+排骨湯', 120, N'飯類'),
    (N'炸醬飯', 50, N'飯類'),
    (N'炸醬飯+排骨湯', 60, N'飯類'),
    (N'肉燥飯', 50, N'飯類'),
    (N'肉燥飯+排骨湯', 60, N'飯類'),
    (N'咖哩飯', 50, N'飯類'),
    (N'豬肉蓋飯', 65, N'飯類'),
    (N'豬肉蓋飯+排骨湯', 75, N'飯類'),
    (N'咖哩飯+排骨湯', 60, N'飯類'),
    (N'豬油拌飯', 50, N'飯類'),
    (N'豬油拌飯+排骨湯', 60, N'飯類'),
    (N'燙青菜', 30, N'其他'),
    (N'水餃(高麗菜/韭菜)', 5, N'其他；每顆'),
    (N'牛肉湯餃(高麗菜/韭菜)', 100, N'其他'),
    (N'牛肉湯(有肉)', 100, N'其他'),
    (N'牛肉湯+燙青菜', 120, N'其他'),
    (N'牛肉湯(無肉)', 50, N'其他'),
    (N'排骨湯', 30, N'其他'),
    (N'現煎荷包蛋', 10, N'其他'),
    (N'蔥花蛋', 15, N'其他'),
    (N'白飯', 10, N'其他')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 山西刀削麵（育才南街）
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'山西刀削麵（育才南街）' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'山西刀削麵（育才南街）', N'菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區育才南街18號', N'04-22275528', N'11:00–14:30、16:30–20:30', 24.148236, 120.686072, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'牛肉麵', 130, N'刀削麵類'),
    (N'榨菜肉絲麵', 85, N'刀削麵類'),
    (N'大滷麵', 80, N'刀削麵類'),
    (N'酸辣麵', 80, N'刀削麵類'),
    (N'炸醬麵', 80, N'刀削麵類'),
    (N'牛肉炒麵', 95, N'刀削麵類'),
    (N'羊肉炒麵', 95, N'刀削麵類'),
    (N'肉絲炒麵', 95, N'刀削麵類'),
    (N'木須炒麵', 95, N'刀削麵類'),
    (N'牛肉細麵', 130, N'細麵類'),
    (N'榨菜肉絲細麵', 85, N'細麵類'),
    (N'大滷細麵', 80, N'細麵類'),
    (N'酸辣細麵', 80, N'細麵類'),
    (N'炸醬細麵', 80, N'細麵類'),
    (N'牛肉燴飯', 130, N'燴飯類'),
    (N'羊肉燴飯', 105, N'燴飯類'),
    (N'豬肉燴飯', 90, N'燴飯類'),
    (N'牛肉蛋炒飯', 95, N'炒飯類'),
    (N'羊肉蛋炒飯', 95, N'炒飯類'),
    (N'什錦蛋炒飯', 95, N'炒飯類'),
    (N'蝦仁蛋炒飯', 95, N'炒飯類'),
    (N'火腿蛋炒飯', 85, N'炒飯類'),
    (N'肉絲蛋炒飯', 85, N'炒飯類'),
    (N'茄汁蛋炒飯', 85, N'炒飯類'),
    (N'牛肉湯', 115, N'湯類'),
    (N'玉米濃湯（小）', 35, N'湯類'),
    (N'玉米濃湯（大）', 60, N'湯類'),
    (N'蛋花湯（小）', 35, N'湯類'),
    (N'蛋花湯（大）', 60, N'湯類'),
    (N'大滷湯（小）', 35, N'湯類'),
    (N'大滷湯（大）', 60, N'湯類'),
    (N'酸辣湯（小）', 35, N'湯類'),
    (N'酸辣湯（大）', 60, N'湯類'),
    (N'皮蛋豆腐', 60, N'點心類'),
    (N'小菜', 30, N'點心類'),
    (N'炒(燙)青菜', 70, N'點心類'),
    (N'炒牛肉', 140, N'點心類'),
    (N'炒羊肉', 140, N'點心類')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 就醬拌
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'就醬拌' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'就醬拌', N'精緻醬拌麵專賣；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區新北里尊賢街38號', NULL, NULL, 24.148741, 120.686064, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'獨家醇醬拌麵', 80, N'醬拌麵'),
    (N'傳統手工醇醬拌麵', 80, N'醬拌麵'),
    (N'韓式泡菜肉醬拌麵', 80, N'醬拌麵'),
    (N'韓式泡菜牛肉醬拌麵', 80, N'醬拌麵'),
    (N'超辣鮪魚肉醬拌麵', 80, N'醬拌麵'),
    (N'三杯肉醬拌麵', 80, N'醬拌麵'),
    (N'紅燒牛肉醬拌麵', 80, N'醬拌麵'),
    (N'沙茶肉醬拌麵', 80, N'醬拌麵'),
    (N'沙茶牛肉醬拌麵', 80, N'醬拌麵'),
    (N'番茄肉醬拌麵', 80, N'醬拌麵'),
    (N'番茄牛肉醬拌麵', 80, N'醬拌麵'),
    (N'黑胡椒肉醬拌麵', 80, N'醬拌麵'),
    (N'黑胡椒牛肉醬拌麵', 80, N'醬拌麵'),
    (N'蒜泥嫩肉醬拌麵', 80, N'醬拌麵'),
    (N'香菇肉醬拌麵', 80, N'醬拌麵'),
    (N'素食拌醬拌麵', 80, N'醬拌麵'),
    (N'咖哩肉醬拌麵', 80, N'醬拌麵'),
    (N'咖哩牛肉醬拌麵', 80, N'醬拌麵'),
    (N'咖哩泡菜肉醬拌麵', 80, N'醬拌麵'),
    (N'咖哩泡菜牛肉醬拌麵', 80, N'醬拌麵'),
    (N'麻婆肉醬拌麵', 80, N'醬拌麵'),
    (N'豚骨拉麵', 130, N'湯麵；照片反光，品名依英文 Ramen 判讀'),
    (N'獨家秘製排骨湯麵', 130, N'湯麵'),
    (N'蒙哥利亞燉牛肉湯麵', 130, N'湯麵；辣'),
    (N'獨家秘製排骨(單點)', 60, N'單點'),
    (N'麵加點叉燒肉', 40, N'單點'),
    (N'每日好湯', 15, N'單點'),
    (N'溏心蛋', 25, N'單點'),
    (N'燙青菜', 35, N'單點'),
    (N'醬拌麵＋每日好湯', 90, N'超值套餐'),
    (N'醬拌麵＋每日好湯＋燙青菜', 120, N'超值套餐'),
    (N'醬拌麵＋每日好湯＋獨家秘製排骨', 140, N'超值套餐')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 傻瓜麵
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'傻瓜麵' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'傻瓜麵', N'菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區錦平里太平路119號', NULL, NULL, 24.148389, 120.682648, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'傻瓜麵（小）', 50, N'麵飯'),
    (N'傻瓜麵（中）', 60, N'麵飯'),
    (N'傻瓜麵（大）', 70, N'麵飯'),
    (N'乾麵（小）', 55, N'麵飯'),
    (N'乾麵（中）', 65, N'麵飯'),
    (N'乾麵（大）', 75, N'麵飯'),
    (N'湯麵', 55, N'麵飯'),
    (N'醇醬拉麵（小）', 70, N'麵飯'),
    (N'醇醬拉麵（大）', 80, N'麵飯'),
    (N'梅干燒肉拉麵（小）', 100, N'麵飯'),
    (N'梅干燒肉拉麵（大）', 105, N'麵飯'),
    (N'梅干燒肉飯（小）', 100, N'麵飯'),
    (N'梅干燒肉飯（大）', 105, N'麵飯'),
    (N'鳳梨雞腿飯（小）', 100, N'麵飯；每週三、六供應'),
    (N'鳳梨雞腿飯（大）', 105, N'麵飯；每週三、六供應'),
    (N'肉燥飯（小）', 45, N'麵飯'),
    (N'肉燥飯（大）', 55, N'麵飯'),
    (N'古早飯（小）', 30, N'麵飯'),
    (N'古早飯（大）', 40, N'麵飯'),
    (N'招牌豆腐(涼拌口味)（小）', 40, N'麵飯'),
    (N'招牌豆腐(涼拌口味)（大）', 50, N'麵飯'),
    (N'燙青菜', 35, N'湯青菜；可詢問'),
    (N'竹筍湯', 35, N'湯青菜；夏季'),
    (N'菜頭魚丸湯', 35, N'湯青菜；冬季'),
    (N'筍干', 40, N'單點'),
    (N'燒肉', 75, N'單點'),
    (N'貢丸', 5, N'單點；每顆'),
    (N'魯蛋', 15, N'單點'),
    (N'皮蛋', 15, N'單點'),
    (N'白飯', 15, N'單點')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 周大福鐵路便當（學士店）
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'周大福鐵路便當（學士店）' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'周大福鐵路便當（學士店）', N'8 個便當以上可外送；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區學士路268號', N'04-22336666', NULL, 24.16153, 120.681105, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'魯炸排骨飯', 90, N'鐵路便當'),
    (N'紅燒軟骨飯', 85, N'鐵路便當'),
    (N'紅燒雞腿飯', 90, N'鐵路便當'),
    (N'爌肉飯', 85, N'鐵路便當'),
    (N'豬腳飯', 90, N'鐵路便當'),
    (N'紅燒牛腩飯', 95, N'鐵路便當'),
    (N'松阪豬肉便當', 90, N'鐵路便當'),
    (N'肉燥便當', 70, N'鐵路便當'),
    (N'菜飯便當', 70, N'鐵路便當'),
    (N'炒滷麵便當', 70, N'鐵路便當'),
    (N'主菜單點', 60, N'鐵路便當'),
    (N'海苔大骨湯', 25, N'湯品'),
    (N'青菜蛋花湯', 30, N'湯品'),
    (N'古早肉燥飯', 30, N'湯品')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 八廚職人弁当
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'八廚職人弁当' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'八廚職人弁当', N'滿 600 元免費外送（限 1 公里）；有 foodpanda、Uber Eats；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區太平路72號', N'04-2229-2100', N'10:30–20:00', 24.148792, 120.682482, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'招牌燒肉弁当', 99, N'弁当'),
    (N'泡菜燒肉弁当', 105, N'弁当'),
    (N'打拋豬肉弁当', 110, N'弁当'),
    (N'照燒雞腿弁当', 115, N'弁当'),
    (N'黃金豬排弁当', 115, N'弁当'),
    (N'和風牛肉弁当', 120, N'弁当'),
    (N'厚燒排骨弁当', 125, N'弁当'),
    (N'蜜汁雞排弁当', 135, N'弁当'),
    (N'日式味噌湯', 30, N'湯'),
    (N'大骨竹筍湯', 30, N'湯'),
    (N'大骨貢丸湯', 30, N'湯'),
    (N'現烤香腸', 15, N'小品'),
    (N'雙色小菜', 35, N'小品'),
    (N'現煎荷包蛋', 15, N'小品'),
    (N'A 現烤香腸＋精選湯品', 35, N'套餐；加購價'),
    (N'B 現烤香腸＋手作好茶', 50, N'套餐；加購價'),
    (N'手作好茶', 45, N'茶；每瓶，三種口味')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 阿六飯筒
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'阿六飯筒' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'阿六飯筒', N'麵類加麵加 15 元；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區太平路109號', N'04-22251735', NULL, 24.148372, 120.682877, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'紅燒牛腩飯', 90, N'飯；燴飯均附湯、青菜、阿給'),
    (N'筍絲控肉飯', 90, N'飯；燴飯均附湯、青菜、阿給'),
    (N'日式咖哩飯', 90, N'飯；燴飯均附湯、青菜、阿給'),
    (N'魚酥飯（大）', 40, N'飯'),
    (N'魚酥飯（中）', 35, N'飯'),
    (N'肉燥飯（大）', 40, N'飯'),
    (N'肉燥飯（中）', 35, N'飯'),
    (N'隔間肉(乾)', 60, N'小菜'),
    (N'粉腸(乾)', 60, N'小菜'),
    (N'紅油抄手', 50, N'小菜'),
    (N'燙青菜', 40, N'小菜'),
    (N'豬耳朵', 30, N'小菜'),
    (N'豆乾', 20, N'小菜'),
    (N'豆皮', 35, N'小菜'),
    (N'滷豆腐', 35, N'小菜'),
    (N'海帶', 15, N'小菜'),
    (N'豬皮', 25, N'小菜'),
    (N'米血', 20, N'小菜'),
    (N'阿給', 25, N'小菜'),
    (N'滷蛋', 15, N'小菜'),
    (N'陽春麵(湯)', 45, N'麵'),
    (N'餛飩麵(湯)', 60, N'麵'),
    (N'細麵(湯)', 45, N'麵'),
    (N'米粉湯', 45, N'麵'),
    (N'切仔麵(湯)', 45, N'麵'),
    (N'粿仔條(湯)', 45, N'麵'),
    (N'鴨肉麵', 70, N'麵'),
    (N'鴨肉冬粉', 70, N'麵'),
    (N'陽春麵(乾)', 45, N'麵'),
    (N'細麵(乾)', 45, N'麵'),
    (N'切仔麵(乾)', 45, N'麵'),
    (N'粿仔條(乾)', 45, N'麵'),
    (N'麻醬麵', 60, N'麵'),
    (N'隔間肉湯', 45, N'湯'),
    (N'粉腸湯', 45, N'湯'),
    (N'餛飩湯', 45, N'湯'),
    (N'紫菜湯', 30, N'湯'),
    (N'魚丸湯', 35, N'湯'),
    (N'豬血湯', 30, N'湯')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 食也現炒小吃
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'食也現炒小吃' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'食也現炒小吃', N'加飯、加麵加 10 元；菜單日期 2026.08.04；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區育才街6巷19號', N'04-22233058', N'週日店休', 24.150457, 120.685121, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'蛋炒飯', 70, N'炒飯類'),
    (N'玉米蛋炒飯', 80, N'炒飯類'),
    (N'香腸蛋炒飯', 90, N'炒飯類'),
    (N'肉絲蛋炒飯', 90, N'炒飯類'),
    (N'雞丁蛋炒飯', 95, N'炒飯類'),
    (N'牛肉蛋炒飯', 100, N'炒飯類'),
    (N'羊肉蛋炒飯', 100, N'炒飯類'),
    (N'蝦仁蛋炒飯', 100, N'炒飯類'),
    (N'什錦蛋炒飯', 100, N'炒飯類'),
    (N'肉絲燴飯', 90, N'燴飯類'),
    (N'雞丁燴飯', 95, N'燴飯類'),
    (N'牛肉燴飯', 100, N'燴飯類'),
    (N'羊肉燴飯', 100, N'燴飯類'),
    (N'蝦仁燴飯', 100, N'燴飯類'),
    (N'什錦燴飯', 100, N'燴飯類'),
    (N'肉絲炒麵', 90, N'炒麵類'),
    (N'雞丁炒麵', 95, N'炒麵類'),
    (N'牛肉炒麵', 100, N'炒麵類'),
    (N'羊肉炒麵', 100, N'炒麵類'),
    (N'蝦仁炒麵', 100, N'炒麵類'),
    (N'什錦炒麵', 100, N'炒麵類'),
    (N'炒青菜', 60, N'現炒類'),
    (N'炒蛤仔', 130, N'現炒類'),
    (N'炒牛肉', 150, N'現炒類'),
    (N'炒羊肉', 150, N'現炒類'),
    (N'肉絲湯麵', 90, N'湯麵類'),
    (N'雞丁湯麵', 95, N'湯麵類'),
    (N'什錦湯麵', 100, N'湯麵類'),
    (N'蛋花湯', 35, N'湯類'),
    (N'貢丸湯', 40, N'湯類'),
    (N'蛤仔湯', 45, N'湯類')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- 五哥牛肉麵
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'五哥牛肉麵' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'五哥牛肉麵', N'麵類可選白細麵/白寬麵/寬冬粉，加麵 20 元；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區新北里一中街96號（愛廣場）', NULL, NULL, 24.149338, 120.685251, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'牛肉湯麵', 80, N'麵'),
    (N'紅燒牛肉麵', 140, N'麵'),
    (N'牛肉乾拌麵', 120, N'麵'),
    (N'爆量牛肉麵', 220, N'麵'),
    (N'牛肉湯', 120, N'湯'),
    (N'單點牛肉', 80, N'單點'),
    (N'水餃(高麗菜/韭菜)', 80, N'水餃'),
    (N'牛肉湯餃(高麗菜/韭菜)', 100, N'水餃'),
    (N'爆汁牛肉丸2顆', 30, N'單點'),
    (N'水煮蛋1顆', 15, N'單點'),
    (N'燙青菜', 40, N'單點')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- n5551211858
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE OsmId = N'n5551211858');
IF @sid IS NULL THROW 50001, N'找不到 OsmId n5551211858 的店家', 1;
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'高麗菜鮮肉煎餃（8粒）', 85, N'流心脆皮煎餃'),
    (N'韓式泡菜煎餃（8粒）', 90, N'流心脆皮煎餃；辣'),
    (N'蜂蜜芥末煎餃（8粒）', 95, N'流心脆皮煎餃'),
    (N'章魚燒風味煎餃（8粒）', 100, N'流心脆皮煎餃'),
    (N'高麗菜鮮肉水餃（10粒）', 75, N'水餃・湯餃'),
    (N'酸辣湯餃（8粒）', 100, N'水餃・湯餃'),
    (N'古早味湯麵/冬粉', 70, N'豐味麵食'),
    (N'榨菜肉絲麵/冬粉', 70, N'豐味麵食'),
    (N'酸辣湯麵', 70, N'豐味麵食'),
    (N'肉燥乾麵', 70, N'豐味麵食'),
    (N'麻辣乾麵', 75, N'豐味麵食；辣'),
    (N'雙醬乾麵', 75, N'豐味麵食；肉燥＋麻醬（含花生成分）'),
    (N'金沙剝椒麵', 85, N'豐味麵食；辣'),
    (N'剝椒皮蛋醬麵', 90, N'豐味麵食；辣'),
    (N'鮮肉小籠湯包（7粒）', 100, N'湯包・爆汁蒸餃'),
    (N'高麗菜鮮肉蒸餃（7粒）', 70, N'湯包・爆汁蒸餃'),
    (N'韓式泡菜蒸餃（7粒）', 75, N'湯包・爆汁蒸餃；辣'),
    (N'酸辣湯', 45, N'淬鍊湯品'),
    (N'福州丸青菜湯', 45, N'淬鍊湯品'),
    (N'榨菜肉絲青菜湯', 45, N'淬鍊湯品'),
    (N'當令青菜', 40, N'汆燙時蔬'),
    (N'胡麻豆腐', 35, N'良伴小菜'),
    (N'涼拌小黃瓜', 40, N'良伴小菜'),
    (N'胡麻青花菜', 40, N'良伴小菜'),
    (N'胡麻秋葵', 45, N'良伴小菜'),
    (N'蒜蓉秋葵', 45, N'良伴小菜'),
    (N'皮蛋豆腐', 45, N'良伴小菜'),
    (N'紅油皮蛋豆腐', 45, N'良伴小菜；辣'),
    (N'滷蛋', 15, N'馥郁滷味；每日限量'),
    (N'滷豆腐', 25, N'馥郁滷味；每日限量'),
    (N'滷米血糕', 25, N'馥郁滷味'),
    (N'滷炸豆包', 25, N'馥郁滷味'),
    (N'滷甜不辣', 30, N'馥郁滷味'),
    (N'滷海帶', 30, N'馥郁滷味'),
    (N'古早味紅茶（500ml）', 25, N'回甘飲品'),
    (N'純白豆漿（500ml）', 30, N'回甘飲品；非基改原料／微糖'),
    (N'豆漿紅茶（500ml）', 30, N'回甘飲品'),
    (N'白桃烏龍無糖冷泡茶（500ml）', 30, N'回甘飲品')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- n3435137817
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE OsmId = N'n3435137817');
IF @sid IS NULL THROW 50001, N'找不到 OsmId n3435137817 的店家', 1;
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'牛肉麵', 110, N'湯麵類'),
    (N'牛肚麵', 110, N'湯麵類'),
    (N'牛肉冬粉', 110, N'湯麵類'),
    (N'牛肉湯麵', 70, N'湯麵類'),
    (N'羊肉麵', 110, N'湯麵類'),
    (N'羊肉冬粉', 110, N'湯麵類'),
    (N'榨菜肉絲麵', 65, N'湯麵類'),
    (N'酸辣麵', 65, N'湯麵類'),
    (N'餛飩麵', 65, N'湯麵類'),
    (N'鮮蝦餛飩麵', 90, N'湯麵類'),
    (N'麻辣麵(湯)', 65, N'湯麵類'),
    (N'肉燥麵(湯)', 50, N'湯麵類'),
    (N'牛肉拌麵', 80, N'乾麵類'),
    (N'牛肚拌麵', 80, N'乾麵類'),
    (N'京醬肉絲麵', 60, N'乾麵類'),
    (N'醡醬麵', 60, N'乾麵類'),
    (N'麻醬麵', 50, N'乾麵類'),
    (N'乾拌麵', 45, N'乾麵類'),
    (N'肉燥意麵', 45, N'乾麵類'),
    (N'鮮蝦抄手', 60, N'抄手類'),
    (N'紅油抄手', 50, N'抄手類'),
    (N'原味抄手', 50, N'抄手類'),
    (N'麻醬抄手', 50, N'抄手類'),
    (N'牛肉醬麵', 65, N'辣味乾麵'),
    (N'豬肉醬麵', 60, N'辣味乾麵'),
    (N'麻辣乾麵', 60, N'辣味乾麵'),
    (N'牛肉湯', 80, N'湯類'),
    (N'羊肉湯', 80, N'湯類'),
    (N'鮮蝦餛飩湯', 70, N'湯類'),
    (N'榨菜肉絲湯', 40, N'湯類'),
    (N'酸辣湯', 30, N'湯類'),
    (N'餛飩湯', 30, N'湯類'),
    (N'魚丸湯', 30, N'湯類'),
    (N'貢丸湯', 30, N'湯類'),
    (N'青菜豆腐湯', 30, N'湯類'),
    (N'蛋花湯', 30, N'湯類'),
    (N'牛肉', 80, N'小菜類'),
    (N'牛肚', 80, N'小菜類'),
    (N'豬頭皮', 40, N'小菜類'),
    (N'豬耳朵', 40, N'小菜類'),
    (N'百頁豆腐', 40, N'小菜類'),
    (N'豆皮', 25, N'小菜類'),
    (N'海帶', 25, N'小菜類'),
    (N'黑豆干', 20, N'小菜類'),
    (N'小豆干', 20, N'小菜類'),
    (N'滷蛋', 15, N'小菜類'),
    (N'燙青菜', 30, N'小菜類')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

-- Mr.Body 台中中友店
SET @sid = (SELECT TOP 1 Id FROM [Store] WHERE Name = N'Mr.Body 台中中友店' AND DataSource = N'Collected');
IF @sid IS NULL
BEGIN
    INSERT INTO [Store] (Name, Description, Address, Phone, OpenHours, Latitude, Longitude, StepFreeEntrance, HasRamp, AccessibleToilet, AccessibilityVerified, AccessibilityKnown, DataSource, StampGoal, IsFeatured, IsDemo, Status, CategoryId, OwnerId, CreatedAt)
    VALUES (N'Mr.Body 台中中友店', N'LINE ID @539ibolf；滿 400 元可外送；訂購 10 份以上每份折 10 元；菜單依店家紙本菜單整理，價格以現場為準', N'404臺中市北區錦平街27號', N'0958-105168', N'11:00–14:00、16:30–19:30（週日公休）', 24.152114, 120.682702, 0, 0, 0, 0, 0, N'Collected', 0, 0, 0, N'Approved', @cat, @owner, SYSDATETIME());
    SET @sid = SCOPE_IDENTITY();
END
INSERT INTO [Product] (StoreId, Name, Price, Description, IsAvailable)
SELECT @sid, v.Name, v.Price, v.Description, 1 FROM (VALUES
    (N'舉重舒肥嫩雞胸（餐盒）', 110, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；475kcal'),
    (N'舉重舒肥嫩雞胸（單點）', 50, N'健身舒肥水煮餐盒；475kcal'),
    (N'拔河拉絲Cheese雞（餐盒）', 130, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；537kcal'),
    (N'拔河拉絲Cheese雞（單點）', 70, N'健身舒肥水煮餐盒；537kcal'),
    (N'馬拉松羅勒烤雞排（餐盒）', 130, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；541kcal'),
    (N'馬拉松羅勒烤雞排（單點）', 70, N'健身舒肥水煮餐盒；541kcal'),
    (N'健力舒肥板腱牛（餐盒）', 155, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；496kcal'),
    (N'健力舒肥板腱牛（單點）', 95, N'健身舒肥水煮餐盒；496kcal'),
    (N'孜然滑翔翼板牛（餐盒）', 175, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；550kcal'),
    (N'孜然滑翔翼板牛（單點）', 115, N'健身舒肥水煮餐盒；550kcal'),
    (N'高空彈跳松阪豬（餐盒）', 145, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；522kcal'),
    (N'高空彈跳松阪豬（單點）', 85, N'健身舒肥水煮餐盒；522kcal'),
    (N'泰拳香茅松阪豬（餐盒）', 155, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；'),
    (N'泰拳香茅松阪豬（單點）', 95, N'健身舒肥水煮餐盒'),
    (N'衝浪酒香鯛魚片（餐盒）', 135, N'健身舒肥水煮餐盒；含藜麥飯、六樣配菜、主餐、醬料五選一；416kcal'),
    (N'衝浪酒香鯛魚片（單點）', 75, N'健身舒肥水煮餐盒；416kcal'),
    (N'藜麥飯', 15, N'加菜區'),
    (N'地瓜', 15, N'加菜區'),
    (N'蛋', 15, N'加菜區'),
    (N'高麗菜', 25, N'加菜區'),
    (N'花椰菜', 25, N'加菜區'),
    (N'蔬食餐盒', 80, N'加菜區；319kcal'),
    (N'蝶泳薄鹽烤鯖魚（挪威）', 170, N'中友店限定餐盒；605kcal'),
    (N'臥推舒肥櫻桃鴨（宜蘭）', 180, N'中友店限定餐盒；605kcal'),
    (N'深潛迷迭香鮭魚排', 190, N'中友店限定餐盒；670kcal'),
    (N'原味豆漿', 25, N'飲品'),
    (N'無糖豆漿', 25, N'飲品'),
    (N'芭娜娜奶昔', 60, N'飲品'),
    (N'蘋果氣泡飲', 30, N'飲品')
) AS v(Name, Price, Description)
WHERE NOT EXISTS (SELECT 1 FROM [Product] p WHERE p.StoreId = @sid AND p.Name = v.Name);

COMMIT TRANSACTION;
PRINT N'菜單匯入完成';

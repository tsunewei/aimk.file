【技術架構】
語言: java 17
框架: spring boot 2
DB: Oracle
SQL: MyBate
schedule 批次作業

--------------------------------------------------

【共通規則】

所有 Schedule Method 執行前皆需：

String functionName = new Throwable().getStackTrace()[0].getMethodName();
long startTime = generalComponent.StartLog("<< " + functionName + " >> -start");

所有 Schedule Method 執行結束時皆需：

generalComponent.EndLog("<< " + functionName + " >> -end", startTime);

--------------------------------------------------
【參考設定檔】 
TClientPrivate.java

--------------------------------------------------
【可以修改清單】 
非這清單的程式異動要先問跟說明修改的項目

OpenResendE0A1ServiceImpl.java
OpenTOpenAmleComponment.java

--------------------------------------------------
【功能需求】 

┌── OpenResendE0A1Schedule
│   ├── package com.fubonlife.amlr.batch.schedule
│   ├── Annotation：@Slf4j
│   ├── resendEFileMain
│   │   ├── 目標執行時間：每天 02:00 AM 台北時間
│   │   └── 呼叫 OpenResendE0A1Service.resendEFileMain()
│   └── resendEFileRelaction
│       ├── 執行時間：每天 02:00 AM 台北時間
│       └── 呼叫 OpenResendE0A1Service.resendEFileRelaction()
│
├── OpenResendE0A1Service
│   └── package com.fubonlife.amlr.common.service
│
├── OpenResendE0A1ServiceImpl implements OpenResendE0A1Service
│   ├── void resendEFileMain()
│   │   ├── List<TOpenAmle> listTOpenAmle = tOpenAmlEComponent.findClient2Map()
│   │   ├── 若 listTOpenAmle 為空，記錄訊息後結束
│   │   └── for (TOpenAmle entityTOpenAmle : listTOpenAmle)
│   │       ├── this.findCustKind(entityTOpenAmle)
│   │       ├── this.findRenew(entityTOpenAmle, mapClientPrivate)
│   │       ├── openResendE0A1Componment.findTGTransId(
│   │       │       mapClientPrivate, "TRANSATION_ID")
│   │       ├── openResendE0A1Componment.findTGSourceId(
│   │       │       mapClientPrivate, "SOURCE_ID")
│   │       ├── openResendE0A1Componment.findTGRoleId(
│   │       │       entityTOpenAmle, mapClientPrivate)
│   │       ├── openResendE0A1Componment.applyOpenAmlResultRule(
│   │       │       entityTOpenAmle, mapClientPrivate)
│   │       ├── 若 isUnitCase4 為 true，unitCase4Cnt + 1
│   │       └── 若 tOpenAmlEComponent.createEfile(
│   │               entityTOpenAmle, mapClientPrivate) 成功，successCnt + 1
│   │
│   ├── findCustKind(entityTOpenAmle)
│   │   ├── custKind 為 "I"
│   │   │   └── openResendE0A1Componment.findClientPrivateMap(entityTOpenAmle)
│   │   ├── custKind 為 "C"
│   │   │   └── openResendE0A1Componment.findClientPublicMap(entityTOpenAmle)
│   │   ├── mapClientPrivate put ("maxCinNo", entityTOpenAmle.getLyIdNo())
│   │   ├── mapClientPrivate put ("maxClientType", entityTOpenAmle.getCustKind())
│   │   └── return mapClientPrivate
│   │
│   ├── findRenew(entityTOpenAmle, mapClientPrivate)
│   │   ├── 若 entityTOpenAmle.getIsRenew() 為 "Y"
│   │   │   └── openResendE0A1Componment.findRenewMap(
│   │   │           entityTOpenAmle, mapClientPrivate)
│   │   └── 否則 return mapClientPrivate
│   │
│   └── void resendEFileRelaction()
│       ├── List<TOpenAmle> listTOpenAmle = tOpenAmlEComponent.findRelaction2Map()
│       └── for (TOpenAmle entityTOpenAmle : listTOpenAmle)
│
├── TOpenAmlEComponent
│   ├── package com.fubonlife.amlr.common.component
│   ├── findClient2Map()
│   │   ├── 建立 List<TOpenAmle> listTOpenAmle
│   │   ├── tOpenAmleMapper.selectResendE0MI()
│   │   ├── tOpenAmleMapper.selectResendE0MC()
│   │   ├── 合併兩個查詢結果至 listTOpenAmle
│   │   └── return listTOpenAmle
│   │
│   └── saveOpenFivjamle0(entityTOpenAmle, mapClientPrivate)
│   │   ├── 若 write_mk 為 "N"，return false
│   │   ├── 更新 entityTOpenAmle 的 unit、roleId、transId、sourceId
│   │   ├── 若 write_Source 為 "R"
│   │   │   └── entityTOpenAmle.setAcctNo(tgPolicyNo)
│   │   ├── 若 tOpenAmleMapper.selectByPrimaryKey(entityTOpenAmle) 不為 null
│   │   │   └── return false
│   │   ├── tOpenAmleMapper.insertReEFile(entityTOpenAmle)
│   │   ├── 新增筆數不為 1 時拋出例外
│   │   └── return true
│   └── findClient2Map()
│      	├── 建立 List<TOpenAmle> listTOpenAmle
│      	├── tOpenAmleMapper.selectResendE0MI_REL()
│      	└── return listTOpenAmle
│
└── OpenResendE0A1Componment
    ├── package com.fubonlife.amlr.common.component
    │
    ├── findClientPrivateMap(entyTOpenAmle)
    │   ├── tClientPrivateMapper.selectByPrimaryKey(entyTOpenAmle.getLyIdNo())
    │   ├── 建立 mapClientPrivate
    │   ├── 放入 updatedDate、unit、tgUnit
    │   └── return mapClientPrivate
    │
    ├── findClientPublicMap(entityTOpenAmle)
    │   ├── tClientPublicMapper.selectByPrimaryKey(entityTOpenAmle.getLyIdNo())
    │   ├── 建立 mapClientPublic
    │   ├── 放入 updatedDate、unit、tgUnit
    │   └── return mapClientPublic
    │
    ├── findRenewMap(entityTOpenAmle, mapClientPrivate)
    │   ├── tClientRelMapper.selectByCinNo(
    │   │       entityTOpenAmle.getLyIdNo(), entityTOpenAmle.getCustKind())
    │   ├── for (TOpenClientRel tClientRel : listTClientRel)
    │   │   ├── relCtype 為 "I"
    │   │   │   └── 從 tClientPrivateMapper 查詢更新日期及 unit
    │   │   ├── relCtype 為 "C"
    │   │   │   └── 從 tClientPublicMapper 查詢更新日期及 unit
    │   │   └── 若 thisUpdateDate 晚於 maxUpdateDate
    │   │       ├── 建立 mapRenew，放入日期、關聯人編號、類型、unit、關係
    │   │       └── 更新 mapClientPrivate 的 maxUpdateDate、mapRenew、
    │   │           maxCinNo、maxClientType、tgUnit
    │   └── return mapClientPrivate
    │
    ├── findTGTransId(mapClientPrivate, labelName)
    │   ├── 以 maxCinNo、maxClientType、labelName 查詢 tClientExpandMapper
    │   ├── 將查詢值放入 mapClientPrivate 的 labelName 與 tgTransId
    │   └── return mapClientPrivate
    │
    ├── findTGSourceId(mapClientPrivate, labelName)
    │   ├── 以 maxCinNo、maxClientType、labelName 查詢 tClientExpandMapper
    │   ├── 將查詢值放入 mapClientPrivate 的 labelName 與 tgSourceId
    │   └── return mapClientPrivate
    │
    ├── findTGRoleId(entityTOpenAmle, mapClientPrivate)
    │   ├── 若最新資料為主檔
    │   │   └── 依 maxCinNo、maxClientType、acctNo 查詢保單角色
    │   ├── 否則使用 mapRenew 的 relShip
    │   ├── mapClientPrivate put ("tgRoleId", tgRoleId)
    │   └── return mapClientPrivate
    │
    └── applyOpenAmlResultRule(entityTOpenAmle, mapClientPrivate)
        ├── tOpenAmlResultMapper.selectDataBySort(
        │       entityTOpenAmle.getLyIdNo(), maxClientType)
        ├── 若返回檔無資料
        │   └── mapClientPrivate put ("write_mk", "Y")
        ├── 若原 tgUnit 為 "7"
        │   ├── 返回檔 unit 非 "7"
        │   │   └── 以返回檔覆寫欄位，write_mk = "Y"，write_Source = "R"
        │   └── 返回檔 unit 為 "7"
        │       └── write_mk = "N"，isUnitCase4 = true
        ├── 若原 tgUnit 非 "7"
        │   ├── 返回檔 unit 為 "7"
        │   │   └── write_mk = "N"，isUnitCase4 = true
        │   └── 返回檔 unit 非 "7" 且與原 unit 不同
        │       └── 以返回檔覆寫欄位，null 轉空字串，
        │           write_mk = "Y"，write_Source = "R"
        └── return mapClientPrivate

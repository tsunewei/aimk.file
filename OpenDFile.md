【技術架構】
語言: java 17
框架: spring boot 2
DB: Oracle
SQL: MyBate
服務: API
--------------------------------------------------
【共通規則】
所有 Controller Method 執行前皆需：

String functionName = new Throwable().getStackTrace()[0].getMethodName();
long startTime = generalComponent.StartLog("<< " + functionName + " >> -start");

所有 Controller Method 執行結束時皆需：

generalComponent.EndLog("<< " + functionName + " >> -end", startTime);

Annotation：@Slf4j
--------------------------------------------------
【測試規則】
1.每一次的修改都要執行回歸測試驗證【測試驗證】
2.修改後的測試不可自行調整驗證項目
2.需完整通過測試未通過需要提供不成功原因

--------------------------------------------------
【可修改清單】 
1.修改前要先列出本次修改的項目與說明
2.非以下程式清單修改前須提出詢問確認不可自行修改

com\fubonlife\amlr\api\controller\OpenDFileController.java
com\fubonlife\amlr\ommon\serviceOpenDFileService.java
com\fubonlife\amlr\common\service\impl\OpenDFileServiceImpl.java
com\fubonlife\amlr\common\component\OpenDFileComponment.java
com\fubonlife\amlr\common\model\aml\DFile.java

com\fubonlife\amlr\api\controller\OpenDFileControllerTest.java
com\fubonlife\amlr\api\service\OpenDFileServiceImplTest.java
--------------------------------------------------
【傳入參數值】 
"callType": "string",
"unit": "string",
"roleID": "string",
"transId": "string",
"sourceId": "string",
"idNo": "string",
"custKind": "string",
"isRead": "string"
}
--------------------------------------------------
【功能需求】 

┌── OpenDFileController
│   ├── com.fubonlife.amlr.api.controller
│   ├── @RequestMapping(value = "/api/open/dfile")
│   ├── @Api(tags = "opendfile", description = "dfile 操作")
│   ├── findDfile(@RequestBody DFile dFile, HttpServletRequest request)
│		 ├── map mapDFile = generalComponent.convertDtoToMap(dFile)
│        ├── String[] retCode = OpenDFileService.verifyApiRequestFormate(mapDFile)
│   	 ├── if(retCode[0].equals("9999")) 判斷檢核有問題回傳error code
│   	 │		└── jsonCode = apiComponent.returnJsonCode(retCode
│		 ├── else
│		 		└── OpenDFileService.findDFile2Json(mapDFile) 使用檢查過的json 資料傳入撈取資料，回傳多筆json 資料
│
├── OpenDFileService
│     └── package com.fubonlife.amlr.common.service
│
├── OpenDFileServiceImpl implements OpenDFileService
│   ├── void verifyApiRequestFormate
│   │	 ├── @Value("${dfile.column.pf1}")
│   │	 │		private String dFileColumnPf1;
│   │	 ├── @Value("${dfile.column.lf2}")
│   │	 │		private String dFileColumnLf1;
│   │	 ├── @Value("${dfile.column.lf3}")
│   │	 │		private String dFileColumnLf3;
│   │	 ├── @Value("${dfile.column.lf4}")
│   │	 │		private String dFileColumnLf4;
│   │    ├── 預設回覆成功code
│   │    ├── ret[0] = OpenApiJsonCodeType.SUCCESS.getCode();
│   │    ├── ret[1] = OpenApiJsonCodeType.SUCCESS.getMessage();
│   │    └── if(this.isValidCallTypeJson(mapDFile)) //不成功回覆錯誤code
│   │       	├── ret[0] = OpenApiJsonCodeType.FAILED.getCode();
│   │       	└── ret[1] = OpenApiJsonCodeType.FAILED.getMessage();
│   ├── String[] isValidCallTypeJson
│   │       ├── type = mapDFile.Type() // 取出交易別PF1, LF2, LF3, LF4
│   │       ├── switch case type = PF1
│   │       │   	├──OpenDFileComponment.verifyTypeInput(mapDFile, type, dFileColumnPf1)
│   │       │   	├──OpenDFileComponment.verifyTypeInput(mapDFile, type, dFileColumnLf2)
│   │       │   	├──OpenDFileComponment.verifyTypeInput(mapDFile, type, dFileColumnLf3)
│   │       │   	├──OpenDFileComponment.verifyTypeInput(mapDFile, type, dFileColumnLf4)
│   │       └── return retCode
│   ├── findDFile2Json 
│   │       ├── TOpenAmldMapper.selectApi(unit, roleID, transId, sourceId, idNo, custKind, isRead)
├── OpenDFileComponment
│   ├── package com.fubonlife.amlr.common.component
│   ├── verifyTypeInput
│   │   ├──	將mapDFile轉成一個 listDFile，符合isValidSubLoopMiss 需要的list 傳入
│   │   ├── apiComponent.isValidMiss(column, listDFile) //檢查欄位json 是不是有傳入
│   │   ├── apiComponent.isValidEmpty(column, listDFile) //檢查欄位json 是不是為空值
├── TOpenAmldMapper
│   └──	TOpenAmldMapper.selectApi
├── TOpenAmldMapper.xml
│   └──	selectApi
			使用SQL 語法撈取tabel t_open_amld 所有欄位，依據傳入的參數，SQL where 條件使用MS sql 如果有傳入值就使用，沒有為null			
--------------------------------------------------
【測試驗證】
 
┌── OpenDFileControllerTest
│   ├── package com.fubonlife.amlr.api.controller; 
│   └── findDfileCall() 
│			1.測試呼叫findDfile 使用【傳入參數值】 呼叫api 正常
├── OpenDFileServiceImplTest
│   ├── package com.fubonlife.amlr.api.service
│   └── verifyApiRequestFormateCall() 
│			1.測試isValidCallTypeJson的json 資料可以正確的對應switch case 要求的參數
├── OpenDFileComponmentTest
    ├── package com.fubonlife.amlr.api.compoment
 	└── verifyTypeInput()
 		├── 測試當所有必要欄位(callType、unit)存在時，verifyTypeInput回傳false
 	 	├── 測試當缺少必要欄位(unit)時，verifyTypeInput回傳true
 	 	├── 測試verifyTypeInput僅驗證欄位是否存在，不驗證欄位值內容
 	 	└── 測試欄位值為空字串("")或null時，只要欄位存在仍視為驗證成功，verifyTypeInput回傳false

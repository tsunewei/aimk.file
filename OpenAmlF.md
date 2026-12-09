technology:
  language: Java 17
  framework: Spring Boot 2
  database: Microsoft SQL Server
  orm: MyBatis
  service_type: API

common_rule:
  controller:
    annotation:
      - "@Slf4j"

    start_log: |
      String functionName = new Throwable().getStackTrace()[0].getMethodName();
      long startTime = generalComponent.StartLog("<< " + functionName + " >> -start");

    end_log: |
      generalComponent.EndLog("<< " + functionName + " >> -end", startTime);

test_rule:
  - 修改 API 程式後，需要動服務確認 service 正常
  - 測試失敗時需提供失敗原因
  - code review 需檢查全部相關邏輯是否符合規格
  - 每次修改後必須執行回歸測試
  - 修改後不可自行調整測試驗證項目
  - 所有測試需完整通過

modifiable_files:
  allowed:
    - com/fubonlife/amlr/api/controller/OpenAmlFController.java
    - com/fubonlife/amlr/common/service/OpenAmlFService.java
    - com/fubonlife/amlr/common/service/impl/OpenAmlFServiceImpl.java
    - com/fubonlife/amlr/common/component/OpenAmlFComponment.java
    - com/fubonlife/amlr/common/model/aml/OpenAmlFModel.java
    - com/fubonlife/amlr/api/controller/OpenAmlFControllerTest.java
    - com/fubonlife/amlr/api/service/OpenAmlFServiceImplTest.java
	- com/fubonlife/amlr/api/compoment/OpenAmlFComponmentTest.java
	- com/fubonlife/amlr/common/mapper/mssql/dbamlr/TOpenAmlfMapper
	- resources/mapper/mssql/dbamlr/TOpenAmlfMapper.xml

  restriction:
    - 修改可以修改清單的程式碼前要把本次預計修改的部分列出並說明
	- 絕對不允許自行刪除必須詢問
    - 非允許清單內的檔案不得修改
    - 修改非允許清單內的檔案前，需先取得確認

request_parameter:
  callType: string
  unit: string
  roleId: string
  transId: string
  sourceId: string
  idNo: string
  custKind: string
  isRead: string
  proDate: string
  totRate: string

function_requirement:

  OpenAmlFController:
    package: com.fubonlife.amlr.api.controller
    request_mapping: /api/open/amlf
    swagger:
      tag: openopenAmlF
      description: amlf 操作

    method:
      name: findAmlF
      parameter:
        - "@RequestBody OpenAmlFModel openAmlF"
        - HttpServletRequest request

      flow:
        - 記錄開始日誌
        - 將 openAmlF 轉為 mapOpenAmlF
        - 呼叫 openAmlFService.verifyApiRequestFormate(mapOpenAmlF)
        - 若回傳代碼為 9999，呼叫 apiComponent.returnJsonCode(retCode)
        - 若檢核通過，呼叫 openAmlFService.findOpenAmLF(mapOpenAmlF)
        - 回傳查詢結果
        - 記錄結束日誌

  OpenAmlFService:
    package: com.fubonlife.amlr.common.service
    methods:
      - verifyApiRequestFormate
      - findOpenAmLF

  OpenAmlFServiceImpl:
    package: com.fubonlife.amlr.common.service.impl
    implements:
      - OpenAmlFService

    properties:
      - openAmlFColumnPf7: "${openAmlF.column.pf7}"
      - openAmlFColumnLf8: "${openAmlF.column.lf8}"
      - openAmlFColumnLf9: "${openAmlF.column.lf9}"
      - openAmlFColumnLf10: "${openAmlF.column.lf10}"

    methods:
      verifyApiRequestFormate:
        return_type: String[]
        logic:
          - 初始結果為 OpenApiJsonCodeType.SUCCESS
          - 呼叫 isValidCallTypeJson(mapOpenAmlF)
          - 依 isValidCallTypeJson 的回傳結果回傳檢核代碼及訊息

      isValidCallTypeJson:
        return_type: String[]
        return_format:
          - 代碼
          - 訊息

        logic:
          - 從 mapOpenAmlF 取得 callType
          - 依 callType 選擇對應的必要欄位設定
          - 呼叫 openAmlFComponment.verifyTypeInput
          - 檢核通過時回傳 SUCCESS 代碼與訊息
          - 檢核失敗時回傳 FAILED 代碼與訊息

        switch:
          PF7: openAmlFColumnPf7
          LF8: openAmlFColumnLf8
          LF9: openAmlFColumnLf9
          LF10: openAmlFColumnLf10

      findOpenAmLF:
        logic:
          - 使用以下 9 個參數呼叫 TOpenAmlfMapper.selectApiOpenAmlF：
          - unit
          - roleId
          - transId
          - sourceId
          - idNo
          - custKind
          - isRead
          - proDate
          - totRate

  OpenAmlFComponment:
    package: com.fubonlife.amlr.common.component

    methods:
      verifyTypeInput:
        return_type: boolean
        logic:
          - 將 mapOpenAmlF 轉為 List<Map<String, Object>>
          - 呼叫 apiComponent.isValidMiss 檢查必要欄位是否存在
          - 呼叫 apiComponent.isValidEmpty 檢查必要欄位是否為空
          - 必要欄位缺少或為空時回傳 true
          - 必要欄位存在且不為空時回傳 false

  TOpenAmlfMapper:
    method:
      name: selectApiOpenAmlF
      parameters:
        - unit
        - roleId
        - transId
        - sourceId
        - idNo
        - custKind
        - isRead
        - proDate
        - totRate

  TOpenAmlfMapperXml:
    mapper: TOpenAmlfMapper.xml
    sql_id: selectApiOpenAmlF

    sql_requirement:
      database: Microsoft SQL Server
      table: T_OPEN_AMLF
      select: all_columns

      optional_conditions:
        - unit
        - roleId
        - transId
        - sourceId
        - idNo
        - custKind
        - isRead
        - proDate
        - totRate

      rules:
        - 傳入值不為 null 時加入對應查詢條件
        - 傳入值為 null 時忽略對應查詢條件
        - 使用 Microsoft SQL Server 相容語法

  OpenAmlFModel:
    package: com.fubonlife.amlr.common.model.aml
    required:
      - callType

    properties:
      callType:
        type: string
        description: 呼叫類別
        example: PF7

      unit:
        type: string
        description: 查詢單位
        example: AML

      roleId:
        type: string
        description: 保單角色
        example: INSURED

      transId:
        type: string
        description: AML交易序號
        example: AML202412010001

      sourceId:
        type: string
        description: 查詢來源
        example: FUBON_APP

      idNo:
        type: string
        description: 身份證／護照號碼
        example: A123456789

      custKind:
        type: string
        description: 身份別
        example: P

      isRead:
        type: string
        description: 是否讀取過
        example: Y

      proDate:
        type: string
        description: 中介檔建立日期
        example: "1151208"

      totRate:
        type: string
        description: AML總評級
        example: H

test_validation:
  OpenAmlFControllerTest:
    package: com.fubonlife.amlr.api.controller
    test_cases:
      - 使用完整參數，驗證 DTO 轉 Map、檢核成功及回傳查詢結果
      - 檢核回傳 9999 時回傳錯誤，且不執行查詢
      - 成功與失敗時皆記錄結束日誌

  OpenAmlFServiceImplTest:
    package: com.fubonlife.amlr.api.service
    test_cases:
      - 驗證 PF7、LF8、LF9、LF10 分別使用對應欄位設定
      - 各 callType 的必要欄位檢核成功及失敗時，分別回傳 0000 與 9999
      - callType 缺少、型別錯誤、空白或不支援時回傳 9999
      - 驗證 9 個查詢參數正確傳入 mapper，並回傳查詢結果
      - 驗證未提供的查詢參數以 null 傳入 mapper

  OpenAmlFComponmentTest:
    package: com.fubonlife.amlr.api.compoment
    test_cases:
      - 各 callType 的必要欄位均存在且有值時回傳 false
      - 各必要欄位缺少、為 null、空字串或空白時回傳 true
      - 各必要欄位為字串 "null" 時回傳 true

code_review:
  OpenAmlFController:
    - 將傳入 JSON 資料轉為 Map
    - 呼叫 verifyApiRequestFormate 檢核傳入資料
    - 檢核代碼為 9999 時回傳錯誤代碼
    - 檢核通過時查詢資料庫

technology:
  language: Java 17
  framework: Spring Boot 2
  database: Oracle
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
  - 每一次修改都必須執行回歸測試驗證
  - 修改後不可自行調整測試驗證項目
  - 所有測試需完整通過
  - 若測試未通過需提供失敗原因

modifiable_files:
  allowed:
    - com/fubonlife/amlr/api/controller/OpenAmlFController.java
    - com/fubonlife/amlr/common/service/OpenAmlFService.java
    - com/fubonlife/amlr/common/service/impl/OpenAmlFServiceImpl.java
    - com/fubonlife/amlr/common/component/OpenAmlFComponment.java
    - com/fubonlife/amlr/common/model/aml/OpenAmlF.java
    - com/fubonlife/amlr/api/controller/OpenAmlFControllerTest.java
    - com/fubonlife/amlr/api/service/OpenAmlFServiceImplTest.java

  restriction:
    - 修改前需先列出本次修改項目與說明
    - 非允許清單內檔案不得修改
    - 需先取得確認後方可修改非允許清單檔案

request_parameter:
  callType: string
  unit: string
  roleID: string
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
        - "@RequestBody OpenAmlF openAmlF"
        - HttpServletRequest request

      flow:
        - mapOpenAmlF = generalComponent.convertDtoToMap(openAmlF)
        - retCode = openAmlFService.verifyApiRequestFormate(mapOpenAmlF)

        - condition:
            if: retCode[0] == "9999"
            then:
              - jsonCode = apiComponent.returnJsonCode(retCode)

        - condition:
            else:
              - openAmlFService.findopenAmlF2Json(mapOpenAmlF)

  OpenAmlFService:
    package: com.fubonlife.amlr.common.service

  OpenAmlFServiceImpl:
    package: com.fubonlife.amlr.common.service.impl
    implements:
      - openAmlFService

    properties:
      - "@Value('${openAmlF.column.pf1}')"
      - private String openAmlFColumnPf1

      - "@Value('${openAmlF.column.lf2}')"
      - private String openAmlFColumnLf2

      - "@Value('${openAmlF.column.lf3}')"
      - private String openAmlFColumnLf3

      - "@Value('${openAmlF.column.lf4}')"
      - private String openAmlFColumnLf4

    methods:

      verifyApiRequestFormate:
        return_type: String[]
        logic:
          - ret[0] = OpenApiJsonCodeType.SUCCESS.code
          - ret[1] = OpenApiJsonCodeType.SUCCESS.message

          - condition:
              if: isValidCallTypeJson(mapOpenAmlF)
              then:
                - ret[0] = OpenApiJsonCodeType.FAILED.code
                - ret[1] = OpenApiJsonCodeType.FAILED.message

      isValidCallTypeJson:
        return_type: String[]

        logic:
          - type = mapOpenAmlF.callType

          - switch:
              PF1:
                - openAmlFComponment.verifyTypeInput(mapOpenAmlF, PF1, openAmlFColumnPf1)

              LF2:
                - openAmlFComponment.verifyTypeInput(mapOpenAmlF, LF2, openAmlFColumnLf2)

              LF3:
                - openAmlFComponment.verifyTypeInput(mapOpenAmlF, LF3, openAmlFColumnLf3)

              LF4:
                - openAmlFComponment.verifyTypeInput(mapOpenAmlF, LF4, openAmlFColumnLf4)

          - return retCode

      findOpenAmlF2Json:
        logic:
          - |
            tOpenAmlFMapper.selectApi(
              unit,
              roleID,
              transId,
              sourceId,
              idNo,
              custKind,
              isRead
            )

  OpenAmlFComponment:
    package: com.fubonlife.amlr.common.component

    methods:

      verifyTypeInput:
        logic:
          - 將 mapOpenAmlF 轉換為 listopenAmlF
          - apiComponent.isValidMiss(column, listopenAmlF)
          - apiComponent.isValidEmpty(column, listopenAmlF)

  TOpenAmldMapper:
    method:
      - selectApi

  TOpenAmldMapperXml:
    mapper: TOpenAmldMapper.xml
    sql_id: selectApi

    sql_requirement:
      table: t_open_amld
      select:
        - all_columns

      where:
        unit: optional
        roleID: optional
        transId: optional
        sourceId: optional
        idNo: optional
        custKind: optional
        isRead: optional

      rule:
        - 傳入值不為 null 時加入查詢條件
        - 傳入值為 null 時忽略該條件
        - Oracle SQL 語法實作
  
  OpenAmlFModel.java:
	  package: com.fubonlife.amlr.common.model.aml
	  type: object
	  required:
		- callType
	  properties:
		callType:
		  type: string
		  description: 呼叫類別
		  example: QUERY

		unit:
		  type: string
		  description: 查詢單位
		  example: AML

		roleID:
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
		  example: 1151208

		totRate:
		  type: string
		  description: AML總評級
		  example: H
  
test_validation:

  OpenopenAmlFControllerTest:
    package: com.fubonlife.amlr.api.controller

    test_case:
      - name: findopenAmlFCall
        description: 使用完整傳入參數呼叫 API 並驗證成功回應

  openAmlFServiceImplTest:
    package: com.fubonlife.amlr.api.service

    test_case:
      - name: verifyApiRequestFormateCall
        description: 驗證 callType 對應至正確 switch case

      - name: verifyPf1Case
        callType: PF1

      - name: verifyLf2Case
        callType: LF2

      - name: verifyLf3Case
        callType: LF3

      - name: verifyLf4Case
        callType: LF4

  openAmlFComponmentTest:
    package: com.fubonlife.amlr.api.component

    test_case:

      - name: verifyTypeInputSuccess
        description: 必要欄位(callType、unit)存在時回傳 false

      - name: verifyTypeInputMissingUnit
        description: 缺少 unit 時回傳 true

      - name: verifyTypeInputOnlyCheckExistence
        description: 僅驗證欄位存在與否，不驗證內容

      - name: verifyTypeInputEmptyString
        description: 欄位值為空字串仍視為存在
        expected: false

      - name: verifyTypeInputNullValue
        description: 欄位值為 null，但欄位存在仍視為存在
        expected: false

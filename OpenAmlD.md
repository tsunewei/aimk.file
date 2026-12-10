technology:
  language: Java
  framework: Spring Boot
  orm: MyBatis
  service_type: API
  database:
    expected: Oracle
    mapper_package: com.fubonlife.amlr.common.mapper.mssql.dbamlr
    note: 實際資料庫連線與 SQL 相容性需依部署環境確認

common_rule:
  controller:
    annotation:
      - "@Slf4j"
    start_log: |
      String functionName = new Throwable().getStackTrace()[0].getMethodName();
      long startTime = generalComponent.StartLog("<< " + functionName + " >> -start");
    end_log: |
      generalComponent.EndLog("<< " + functionName + " >> -end", startTime);
    end_log_execution: finally

test_rule:
  - 修改 API 程式後需動服務並確認正常
  - 修改後需執行回歸測試
  - 不自行調整既有測試驗證項目
  - 所有測試需完整通過
  - 測試未通過時需列出原因

request_parameter:
  callType: string
  unit: string
  roleID: string
  transId: string
  sourceId: string
  idNo: string
  custKind: string
  isRead: string

function_requirement:
  OpenAmlDController:
    package: com.fubonlife.amlr.api.controller
    request_mapping: /api/open/amld
    swagger:
      tag: opendfile
      description: dfile 操作
    method:
      name: findAmlD
      http_method: POST
      parameters:
        - "@RequestBody OpenAmlDModel openAmlD"
        - HttpServletRequest request
      flow:
        - "mapOpenAmlD = generalComponent.convertDtoToMap(openAmlD)"
        - "retCode = openDFileService.verifyApiRequestFormate(mapOpenAmlD)"
        - condition:
            if: 'retCode[0] == "9999"'
            then:
              - return apiComponent.returnJsonCode(retCode)
            else:
              - return ResponseEntity.ok(openDFileService.findOpenAmlD(mapOpenAmlD))
        - 在 finally 執行結束日誌
      response:
        validation_error:
          http_status: 200
          body: ApiResponseDto，包含 retCode 的代碼與訊息
        success:
          http_status: 200
          body: D 檔查詢結果清單

  OpenAmlDService:
    package: com.fubonlife.amlr.common.service
    methods:
      - "String[] verifyApiRequestFormate(Map<String, Object> mapDFile)"
      - "Object findOpenAmlD(Map<String, Object> mapDFile)"

  OpenAmlDServiceImpl:
    package: com.fubonlife.amlr.common.service.impl
    implements:
      - OpenAmlDService
    properties:
      - name: dFileColumnPf1
        value: "${openAmlF.column.pf1}"
      - name: dFileColumnLf2
        value: "${openAmlF.column.lf2}"
      - name: dFileColumnLf3
        value: "${openAmlF.column.lf3}"
      - name: dFileColumnLf4
        value: "${openAmlF.column.lf4}"
    methods:
      verifyApiRequestFormate:
        return_type: String[]
        logic:
          - '初始化 ret 為 ["0000", "success"]'
          - isValidCallTypeJson 回傳 true 時，ret 改為 ["9999", "failed"]
          - return ret

      isValidCallTypeJson:
        return_type: boolean
        meaning:
          "true": 檢核失敗
          "false": 檢核通過
        logic:
          - mapOpenAmlD 為 null 或 callType 不是字串時，回傳 true
          - type 為 callType 去除前後空白後的值
          - switch:
              PF1: "openDFileComponment.verifyTypeInput(mapOpenAmlD, type, dFileColumnPf1)"
              LF2: "openDFileComponment.verifyTypeInput(mapOpenAmlD, type, dFileColumnLf2)"
              LF3: "openDFileComponment.verifyTypeInput(mapOpenAmlD, type, dFileColumnLf3)"
              LF4: "openDFileComponment.verifyTypeInput(mapOpenAmlD, type, dFileColumnLf4)"
              default: 回傳 true

      findOpenAmlD:
        return_type: List<TOpenAmld>
        logic:
          - 從 Map 取得七個查詢條件，null 保持 null，其餘轉為字串
          - |
            return tOpenAmldMapper.selectApi(
              unit, roleID, transId, sourceId, idNo, custKind, isRead
            );

  OpenDFileComponment:
    package: com.fubonlife.amlr.common.component
    method:
      name: verifyTypeInput
      return_type: boolean
      flow:
        - 將 mapOpenAmlD 包成單筆 List
        - "missingMessage = apiComponent.isValidMiss(column, listDFile)"
        - "emptyMessage = apiComponent.isValidEmpty(column, listDFile)"
        - 任一訊息非空時記錄警告並回傳 true
        - 否則回傳 false
      empty_check: null、空白字串或字串 null 視為空值

  TOpenAmldMapper:
    package: com.fubonlife.amlr.common.mapper.mssql.dbamlr
    method:
      name: selectApi
      return_type: List<TOpenAmld>
      parameters:
        - unit
        - roleID
        - transId
        - sourceId
        - idNo
        - custKind
        - isRead

  TOpenAmldMapperXml:
    mapper: TOpenAmldMapper.xml
    sql_id: selectApi
    table: T_OPEN_AMLD
    result_map: BaseResultMap
    select: 指定欄位清單；不是 SELECT *，且未包含 ID
    conditions:
      unit: UNIT
      roleID: ROLE_ID
      transId: TRANS_ID
      sourceId: SOURCE_ID
      idNo: ID_NO
      custKind: CUST_KIND
      isRead: IS_READ
    rule:
      - 使用 NULLIF 與 OR 組合可選條件
      - null 或空字串不限制該欄位
      - 非空值以等號比對

  OpenAmlDModel:
    package: com.fubonlife.amlr.common.model.aml
    required:
      - callType
    properties:
      callType:
        type: string
        description: 呼叫類別
        default: ""
      unit:
        type: string
        description: 查詢單位
      roleID:
        type: string
        description: 保單角色
      transId:
        type: string
        description: AML交易序號
      sourceId:
        type: string
        description: 查詢來源
      idNo:
        type: string
        description: 身份證／護照號碼
      custKind:
        type: string
        description: 身份別
      isRead:
        type: string
        description: 是否讀取過

test_validation:
  OpenAmlDControllerTest:
    package: com.fubonlife.amlr.api.controller
    
    cases:
      - findDfileReturnsServiceDataWhenValidationSucceeds
        description: |
          驗證 API 請求格式檢核成功時，
          Controller 會呼叫 findOpenAmlD() 並回傳查詢結果。
    
      - findDfileReturnsValidationErrorWhenValidationFails
        description: |
          驗證 API 請求格式檢核失敗時，
          Controller 直接回傳錯誤訊息，
          不執行 findOpenAmlD() 查詢。
    
      - findDfileValidatesLf2RequiredFields
        description: |
          驗證 LF2 查詢模式必填欄位：
          sourceId、isRead。
          使用參數化測試驗證欄位完整與缺漏情境，
          確認是否正確執行 Mapper 查詢。
    
      - findDfileValidatesPf1RequiredFields
        description: |
          驗證 PF1 查詢模式必填欄位：
          unit、roleID、transId、sourceId、idNo、custKind。
          使用參數化測試驗證各欄位組合，
          確認資料格式驗證與 Mapper 查詢流程。
    
      - findDfileValidatesLf3RequiredFields
        description: |
          驗證 LF3 查詢模式必填欄位：
          unit、isRead。
          使用參數化測試驗證欄位完整與缺漏情境，
          確認是否正確執行 Mapper 查詢。
    
      - findDfileValidatesLf4RequiredFields
        description: |
          驗證 LF4 查詢模式必填欄位：
          unit、transId、sourceId。
          使用參數化測試驗證欄位完整與缺漏情境，
          確認是否正確執行 Mapper 查詢。

  OpenAmlDServiceImplTest:
    package: com.fubonlife.amlr.api.service
    cases:
      - name: verifyApiRequestFormateCall
        callTypes: [PF1, LF2, LF3, LF4]

  OpenAmlDComponmentTest:
    package: com.fubonlife.amlr.api.compoment
    cases:
      - verifyTypeInput_ShouldReturnFalse_WhenRequiredFieldsExist
      - verifyTypeInput_ShouldReturnTrue_WhenRequiredFieldIsMissing
      - verifyTypeInput_ShouldCheckPresenceRatherThanEmptyValues

code_review:
  controller:
    - 請求物件轉為 Map 後呼叫格式檢核
    - 回傳碼為 9999 時回傳錯誤，不查詢資料庫
    - 其他回傳碼呼叫 findOpenAmlD 查詢
    - finally 執行結束日誌
  findings:
    - Service 使用 openAmlF.column.pf1 等設定鍵；local 設定中的 D 檔鍵為 openAmlD.column.pf1 等，需確認實際設定來源。
    - local 的 PF1 欄位設定使用 roleId，Model 欄位宣告為 roleID，需確認實際轉換後的 Map 鍵名一致。
    - Component 實際檢查空值，但 Component 測試包含僅檢查欄位存在的預期，兩者不一致。
    - Controller 使用的 request body 沒有標註 @Valid；不可僅依 Model 的 @NotNull 推定會觸發 Bean Validation。
    - 未確認目前 SQL 在目標 Oracle 環境的實際執行結果。

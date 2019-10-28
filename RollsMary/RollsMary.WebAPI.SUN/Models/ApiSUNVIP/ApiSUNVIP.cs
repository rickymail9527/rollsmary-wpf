using Newtonsoft.Json;
using RollsMary.WebAPI.SUN.Models.ApiSUNVIP;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models {

    #region Request Models 

    #region TipsTran 水錢RT
    public class SetTipsTranRecordRt {
        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string pLocation { get; set; }

        [JsonProperty(PropertyName = "agentList")]
        public List<AgentLstDataModel> pAgentList { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLstDataModel> pStaffList { get; set; }

        [JsonProperty(PropertyName = "currencyCode")]
        public string pCurrencyCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }


        [JsonProperty(PropertyName = "paymentMethod")]
        public string pPaymentMethod { get; set; }

        [JsonProperty(PropertyName = "managerRemark")]
        public string pManagerRemark { get; set; }

        [JsonProperty(PropertyName = "managerUsrId")]
        public long pManagerUsrId { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/

    }

    public class SetTipsTran_AfterDepositRt {
        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

        [JsonProperty(PropertyName = "refInvoiceNo")]
        public string pRefInvoiceNo { get; set; }

        [JsonProperty(PropertyName = "refCurrencyCode")]
        public string pRefCurrencyCode { get; set; }

        [JsonProperty(PropertyName = "refAmount")]
        public decimal pRefAmount { get; set; }

        [JsonProperty(PropertyName = "depositorRemark")]
        public string pDepositorRemark { get; set; }

        [JsonProperty(PropertyName = "depositorUsrId")]
        public long pDepositorUsrId { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/

    }

    public class GetTipsTranFilterRt {
        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime pToDate { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/
    }

    public class GetVIPServiceRecordByUsrRt {
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; } /*可以byUSER,ROWID其中一種,notallownull*/

        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }
    }

    #endregion

    #region AgentContact RT

    public class setVIPRollTranInTouchRecordRt {
        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

        [JsonProperty(PropertyName = "latitude")]
        public decimal pLatitude { get; set; }

        [JsonProperty(PropertyName = "longitude")]
        public decimal pLongitude { get; set; }

        [JsonProperty(PropertyName = "publicIP")]
        public string pPublicIP { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public long pRollTranNo { get; set; }

        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime pRecordDatetime { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityList")]
        public List<InTouchAgentIdentityDataModel> pInTouchAgentIdentityList { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*PROCESS = 處理中/COMPLETE = 已完成/CANCEL = 已取消*/

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLstDataModel> pStaffList { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }


    }

    public class setVIPServiceRecordRt {
        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

        [JsonProperty(PropertyName = "latitude")]
        public decimal pLatitude { get; set; }

        [JsonProperty(PropertyName = "longitude")]
        public decimal pLongitude { get; set; }

        [JsonProperty(PropertyName = "publicIP")]
        public string pPublicIP { get; set; }

        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime pRecordDatetime { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public long pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityList")]
        public List<InTouchAgentIdentityDataModel> pInTouchAgentIdentityList { get; set; }

        [JsonProperty(PropertyName = "inTouchType")]
        public string pInTouchType { get; set; }

        [JsonProperty(PropertyName = "servicesCategory")]
        public string pServicesCategory { get; set; } /*category and subCategory 參考附件*/

        [JsonProperty(PropertyName = "servicesSubCategory")]
        public string pServicesSubCategory { get; set; } /*category and subCategory 參考附件*/

        [JsonProperty(PropertyName = "compNo")]
        public int? pCompNo { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*PROCESS = 處理中/COMPLETE = 已完成/CANCEL = 已取消*/

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLstDataModel> pStaffList { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public long pRollTranNo { get; set; } /*rollTranNo 是當sunpeople 是由場面見客系統生成時, 就會填入這個數據*/

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "XBR")]
        public char pIsCrossborder { get; set; }

    }


    public class GetVIPLiveOnSiteRollTranListRt {
        [JsonProperty(PropertyName = "compno")]
        public int? pCompNo { get; set; }
    }

    public class GetVIPRollTranInTouchListRt {
        [JsonProperty(PropertyName = "rollTranNo")]
        public string pTranNo { get; set; }
    }

    #endregion


    #region Response Models
    public class GetTipsOptionListRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "currency")]
        public List<GetTipsOptionLstDataModel> wLst_currency { get; set; }

        [JsonProperty(PropertyName = "paymentMethod")]
        public List<GetTipsOptionLstDataModel> wLst_paymentMethod { get; set; }

        [JsonProperty(PropertyName = "region")]
        public List<GetTipsOptionLstDataModel> wLst_region { get; set; }

        [JsonProperty(PropertyName = "status")]
        public List<GetTipsOptionLstDataModel> wLst_status { get; set; }

    }

    public class SetTipsTranRecordRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public ResultDataModel wResult { get; set; }
    }

    public class SetTipsTran_AfterDepositRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public ResultDataModel wResult { get; set; }
    }

    public class GetTipsTranFilterRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public List<GetTipsTranFilterDataModel> wResult { get; set; }
    }

    //
    public class setVIPRollTranInTouchRecordRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public ResultDataModel wResult { get; set; }
    }

    public class setVIPServiceRecordRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "result")]
        public ResultDataModel wResult { get; set; }
    }

    public class GetVIPLiveOnSiteRollTranListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<GetVIPLiveOnSiteRollTranListModel> wLst { get; set; }
    }

    public class GetVIPInTouchOptionSetListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "compNo")]
        public List<OptionLstModel> wCompLst { get; set; }

        [JsonProperty(PropertyName = "onFloorStatus")]
        public List<OptionLstModel> wFloorStatusLst { get; set; }

        [JsonProperty(PropertyName = "region")]
        public List<GetVIPInTouchOptionSetListModel_region> wRegionLst { get; set; }

        [JsonProperty(PropertyName = "inTouchStatus")]
        public List<OptionLstModel> wInTouchStatusLst { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public List<OptionLstModel> wInTouchAgentIdentityLst { get; set; }
    }


    public class GetVIPServiceRecordByUsrRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<GetVIPServiceRecordByUsr_Detail> GetVIPServiceRecordByUsr_Detail { get; set; }
    }


    #endregion

    #endregion

    #region Data Models

    //public class SUNVIPApiResponseBase {
    //    [JsonProperty(PropertyName = "wMsgNo")]
    //    public int wCode { get; set; }

    //    [JsonProperty(PropertyName = "wSuccess")]
    //    public bool wSuccess { get; set; }

    //    [JsonProperty(PropertyName = "wMsg")]
    //    public string wMessage { get; set; }
    //}

    public class GetTipsOptionLstDataModel {
        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wName { get; set; }

        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }
    }

    public class AgentLstDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public long wAgentCodeIn { get; set; }

    }

    public class StaffLstDataModel {
        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }
    }

    public class StaffLstDetailDataModel {
        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }

        [JsonProperty(PropertyName = "usrCName")]
        public string wUsrCName { get; set; }

        [JsonProperty(PropertyName = "usrEName")]
        public string wUsrEName { get; set; }

        [JsonProperty(PropertyName = "usrEmpNo")]
        public string wUsrEmpNo { get; set; }
    }

    public class AuditLogDataModel {
        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "updateUsrId")]
        public long wUpdateUsrId { get; set; }

        [JsonProperty(PropertyName = "updateUsrCName")]
        public string wUpdateUsrCName { get; set; }

        [JsonProperty(PropertyName = "updateUsrEName")]
        public string wUpdateUsrEName { get; set; }

        [JsonProperty(PropertyName = "updateDatetime")]
        public DateTime wUpdateDatetime { get; set; }

        [JsonProperty(PropertyName = "updateUsrEmpNo")]
        public string wUpdateUsrEmpNo { get; set; }
    }


    public class InTouchAgentIdentityDataModel {
        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public string pInTouchAgentIdentity { get; set; }
    }

    public class InTouchAgentIdentityListModel {
        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public string pInTouchAgentIdentity { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityName")]
        public string pInTouchAgentIdentityName { get; set; }

    }


    public class AgentLstFilterDataModel {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string pAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }
    }

    public class UsrLstFilterDataModel {
        [JsonProperty(PropertyName = "usrId")]
        public long pUsrID { get; set; }

        [JsonProperty(PropertyName = "usrCName")]
        public string pUsrCName { get; set; }

        [JsonProperty(PropertyName = "usrEName")]
        public string pUsrEName { get; set; }
    }


    public class GetTipsTranFilterDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long wRowid { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }

        [JsonProperty(PropertyName = "locationName")]
        public string wLocationName { get; set; }

        [JsonProperty(PropertyName = "agentList")]
        public List<AgentLstFilterDataModel> pAgentList { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<UsrLstFilterDataModel> pStaffList { get; set; }

        [JsonProperty(PropertyName = "currencyCode")]
        public string pCurrencyCode { get; set; }

        [JsonProperty(PropertyName = "amount")]
        public decimal pAmount { get; set; }

        [JsonProperty(PropertyName = "paymentMethod")]
        public string pPaymentMethod { get; set; }

        [JsonProperty(PropertyName = "paymentMethodName")]
        public string pPaymentMethodName { get; set; }

        [JsonProperty(PropertyName = "managerRemark")]
        public string pManagerRemark { get; set; }

        [JsonProperty(PropertyName = "managerUsrId")]
        public long pManagerUsrId { get; set; }

        [JsonProperty(PropertyName = "managerCName")]
        public string pManagerCName { get; set; }

        [JsonProperty(PropertyName = "managerEName")]
        public string pManagerEName { get; set; }

        [JsonProperty(PropertyName = "refCurrencyCode")]
        public string pRefCurrCode { get; set; }

        [JsonProperty(PropertyName = "refAmount")]
        public decimal pRefAmount { get; set; }


        [JsonProperty(PropertyName = "refInvoiceNo")]
        public string pRefInvoiceNo { get; set; }

        [JsonProperty(PropertyName = "depositorRemark")]
        public string pDepositorRemark { get; set; }

        [JsonProperty(PropertyName = "depositorUsrId")]
        public long pDepsitorUsrID { get; set; }

        [JsonProperty(PropertyName = "depositorCName")]
        public string pDepsitorCName { get; set; }

        [JsonProperty(PropertyName = "depositorEName")]
        public string pDepsitorEName { get; set; }

        [JsonProperty(PropertyName = "createDatetime")]
        public DateTime pCreateDatetime { get; set; }

        [JsonProperty(PropertyName = "updateDatetime")]
        public DateTime pUpdateDatetime { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/


    }

    public class GetVIPLiveOnSiteRollTranListModel {

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public string wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }


        [JsonProperty(PropertyName = "agentIdentity")]
        public List<GetVIPLiveOnSiteRollTranListModel_Agent> wAgentIdLst { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public string wTranNo { get; set; }

        [JsonProperty(PropertyName = "inDateTime")]
        public DateTime wInDateTime { get; set; }

        [JsonProperty(PropertyName = "outDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "rollingKey")]
        public decimal wRollingKey { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "totalRolling")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal wWinLoss { get; set; }

        [JsonProperty(PropertyName = "inTouchStatus")]
        public string wInTouchStatus { get; set; }

        [JsonProperty(PropertyName = "followUpPerson")]
        public List<GetVIPLiveOnSiteRollTranListModel_AgentFollow> wAgentFollowLst { get; set; }



    }

    public class GetVIPLiveOnSiteRollTranListModel_Agent {

        [JsonProperty(PropertyName = "dept")]
        public string wDeptCode { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wAgentType { get; set; }

        [JsonProperty(PropertyName = "typeName")]
        public string wAgentTypeName { get; set; }

    }

    public class GetVIPLiveOnSiteRollTranListModel_AgentFollow {

        [JsonProperty(PropertyName = "cName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "eName")]
        public string wName { get; set; }

        [JsonProperty(PropertyName = "isMainContact")]
        public char wIsMainInCharge { get; set; }

        [JsonProperty(PropertyName = "teamName")]
        public string wTeamName { get; set; }

        [JsonProperty(PropertyName = "empNo")]
        public string wEmpNo { get; set; }

        [JsonProperty(PropertyName = "adAccount")]
        public string wADAccount { get; set; }

    }



    public class GetVIPRollTranInTouchListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<GetVIPRollTranInTouchListModel> wLst { get; set; }
    }


    public class GetVIPRollTranInTouchListModel {
        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime? wCurDateTime { get; set; }

        [JsonProperty(PropertyName = "wAgentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string wAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wAgentCName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string wNickName { get; set; }

        [JsonProperty(PropertyName = "agentLevel")]
        public string wAgentLevel { get; set; }

        [JsonProperty(PropertyName = "agentType")]
        public string wAgentType { get; set; }


        [JsonProperty(PropertyName = "agentIdentity")]
        public List<GetVIPLiveOnSiteRollTranListModel_Agent> wAgentIdLst { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string wCompCName { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public string wTranNo { get; set; }


        [JsonProperty(PropertyName = "inDateTime")]
        public DateTime wInDateTime { get; set; }

        [JsonProperty(PropertyName = "outDateTime")]
        public DateTime? wOutDateTime { get; set; }

        [JsonProperty(PropertyName = "currency")]
        public string wCurrCode { get; set; }
        [JsonProperty(PropertyName = "rollingKey")]
        public decimal wRollingKey { get; set; }

        [JsonProperty(PropertyName = "totalRolling")]
        public decimal wRolling { get; set; }

        [JsonProperty(PropertyName = "winLoss")]
        public decimal wWinLoss { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wInTouchStatus { get; set; }

        [JsonProperty(PropertyName = "statusName")]
        public string wInTouchStatusDesc { get; set; }

        [JsonProperty(PropertyName = "followUpPerson")]
        public List<GetVIPLiveOnSiteRollTranListModel_AgentFollow> wAgentFollowLst { get; set; }

        [JsonProperty(PropertyName = "inTouchList")]
        public List<GetVIPRollTranInTouchListModel_TouchLst> wInTouchLst { get; set; }


    }
    public class GetVIPRollTranInTouchListModel_TouchLst {
        [JsonProperty(PropertyName = "rowid")]
        public long RowId { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityList")]
        public List<GetVIPRollTranInTouchListModel_InTouchAgentIdentityList> wInTouchAgentIdentityLst { get; set; }


        [JsonProperty(PropertyName = "remark")]
        public string wRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string wStatus { get; set; }

        [JsonProperty(PropertyName = "statusName")]
        public string wStatusName { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<GetVIPRollTranInTouchListModel_StaffList> wStaffLst { get; set; }

        [JsonProperty(PropertyName = "updDatetime")]
        public DateTime wUpdDatetime { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long wUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "updUsrEmpNo")]
        public string wUpdUsrEmpNo { get; set; }

        [JsonProperty(PropertyName = "updUsrCName")]
        public string wUpdUsrCName { get; set; }

        [JsonProperty(PropertyName = "updUsrEName")]
        public string wUpdUsrEName { get; set; }



    }

    public class GetVIPRollTranInTouchListModel_InTouchAgentIdentityList {
        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public string wInTouchAgentIdentity { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityName")]
        public string wInTouchAgentIdentityName { get; set; }
    }

    public class GetVIPRollTranInTouchListModel_StaffList {
        [JsonProperty(PropertyName = "usrId")]
        public long wUsrId { get; set; }

        [JsonProperty(PropertyName = "usrCName")]
        public string wUsrCName { get; set; }

        [JsonProperty(PropertyName = "usrEName")]
        public string wUsrEName { get; set; }

        [JsonProperty(PropertyName = "usrEmpNo")]
        public string wUsrEmpNo { get; set; }
    }

    //Option Set for 見客系統

    public class OptionLstModel {
        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }

    }

    public class GetVIPInTouchOptionSetListModel_region {

        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }

        [JsonProperty(PropertyName = "location")]
        public List<OptionLstModel> wLocLst { get; set; }
    }

    public class GetVIPServicesOptionSetRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "compNo")]
        public List<OptionLstModel> wCompLst { get; set; }


        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public List<OptionLstModel> wInTouchAgentIdentityLst { get; set; }


        [JsonProperty(PropertyName = "inTouchType")]
        public List<OptionLstModel> wInTouchTypeLst { get; set; }

        [JsonProperty(PropertyName = "servicesCategory")]
        public List<GetVIPServicesOptionSet_servicesCategory> wServicesCategoryLst { get; set; }


        [JsonProperty(PropertyName = "serviceRecordStatus")]
        public List<OptionLstModel> wServiceRecordStatusLst { get; set; }
    }
    public class GetVIPServicesOptionSet_servicesCategory {

        [JsonProperty(PropertyName = "code")]
        public string wCode { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string wTitle { get; set; }

        [JsonProperty(PropertyName = "sorting")]
        public int wSorting { get; set; }

        [JsonProperty(PropertyName = "servicesSubCategory")]
        public List<OptionLstModel> wSucCatLst { get; set; }
    }


    public class GetVIPRealTimeWorkOptionSetRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "realTimeWorkType")]
        public List<OptionLstModel> wRealTimeWorkTypeLst { get; set; }

        [JsonProperty(PropertyName = "breakType")]
        public List<OptionLstModel> wBreakType { get; set; }

        [JsonProperty(PropertyName = "locationType")]
        public List<OptionLstModel> wLocationType { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public List<OptionLstModel> wCompLst { get; set; }

        [JsonProperty(PropertyName = "nonAgentJobType")]
        public List<OptionLstModel> wNonAgentJobTypeLst { get; set; }


    }

    public class GetVIPServiceRecordByUsr_Detail {
        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime pRecordDatetime { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string pAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }

        [JsonProperty(PropertyName = "inTouchAgentIdentityList")]
        public List<InTouchAgentIdentityListModel> pInTouchAgentIdentityList { get; set; }

        [JsonProperty(PropertyName = "inTouchType")]
        public string pInTouchType { get; set; }

        [JsonProperty(PropertyName = "inTouchTypeName")]
        public string pInTouchTypeName { get; set; }

        [JsonProperty(PropertyName = "servicesCategory")]
        public string pServicesCategory { get; set; }

        [JsonProperty(PropertyName = "servicesCategoryName")]
        public string pServicesCategoryName { get; set; }

        [JsonProperty(PropertyName = "servicesSubCategory")]
        public string pServicesSubCategory { get; set; }

        [JsonProperty(PropertyName = "servicesSubCategoryName")]
        public string pServicesSubCategoryName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "xbr")]
        public char pXBR { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string pCompName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string pStatus { get; set; }

        [JsonProperty(PropertyName = "statusName")]
        public string pStatusName { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLstDetailDataModel> pStaffList { get; set; }

        [JsonProperty(PropertyName = "auditLog")]
        public List<AuditLogDataModel> pAuditLogLst { get; set; }

        [JsonProperty(PropertyName = "rollTranNo")]
        public string pRollTranNo { get; set; } /*rollTranNo 是當sunpeople 是由場面見客系統生成時, 就會填入這個數據*/

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "updUsrEmpNo")]
        public string pUpdUsrEmpNo { get; set; }

        [JsonProperty(PropertyName = "updUsrCName")]
        public string pUpdUsrCName { get; set; }

        [JsonProperty(PropertyName = "updUsrEName")]
        public string pUpdUsrEName { get; set; }
    }





    #endregion

}


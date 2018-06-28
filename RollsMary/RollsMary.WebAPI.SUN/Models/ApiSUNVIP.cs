using Newtonsoft.Json;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Xml.Linq;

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
        public char pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/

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
        public char pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/

    }

    public class GetTipsTranFilterRt {
        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime pFromDate { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime pToDate { get; set; }

        [JsonProperty(PropertyName = "status")]
        public char pStatus { get; set; } /*O = OPEN = 未存款, D = CANCEL = 已取消,C = CLOSE = 已存款*/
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
        public int pCompNo { get; set; }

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
    }



    #endregion


    #endregion


    #region Response Models
    public class GetTipsOptionListRp : SUNVIPApiResponseBase {

        [JsonProperty(PropertyName = "currency")]
        public List<GetTipsOptionLstDataModel> wLst_currency { get; set; }

        [JsonProperty(PropertyName = "paymentMethod")]
        public List<GetTipsOptionLstDataModel> wLst_paymentMethod { get; set; }

        [JsonProperty(PropertyName = "region")]
        public List<GetTipsOptionLstDataModel> wLst_region { get; set; }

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


    #endregion

    #region Data Models

    public class SUNVIPApiResponseBase {
        [JsonProperty(PropertyName = "wMsgNo")]
        public int wCode { get; set; }

        [JsonProperty(PropertyName = "wSuccess")]
        public bool wSuccess { get; set; }

        [JsonProperty(PropertyName = "wMsg")]
        public string wMessage { get; set; }
    }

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

    public class ResultDataModel {
        [JsonProperty(PropertyName = "rowid")]
        public long wRowid { get; set; }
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

    public class InTouchAgentIdentityDataModel {
        [JsonProperty(PropertyName = "inTouchAgentIdentity")]
        public string pInTouchAgentIdentity { get; set; }
    }


    #endregion

}


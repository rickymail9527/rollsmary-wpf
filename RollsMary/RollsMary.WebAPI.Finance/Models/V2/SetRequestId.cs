using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class SetRequestIdRt {
        [JsonProperty(PropertyName = "licenseKey")]
        public string pLicenseKey { get; set; }

        [JsonProperty(PropertyName = "sysSource")]
        public string pSysSource { get; set; }

        [JsonProperty(PropertyName = "sysFunction")]
        public string pSysFunction { get; set; }

        [JsonProperty(PropertyName = "appsId")]
        public string pAppsId { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeInAuth")]
        public string pAgentCodeIn_Auth { get; set; }

        [JsonProperty(PropertyName = "guid")]
        public string pRefGuid { get; set; }

        [JsonProperty(PropertyName = "verifyDigits")]
        public string pVerifyDigits { get; set; }

        [JsonProperty(PropertyName = "passwordType")]
        public string pPasswordType { get; set; }

        [JsonProperty(PropertyName = "appType")]
        public string pAppType { get; set; }


        //[JsonProperty(PropertyName = "ueAppsSetTelebetTranFundConfirmData")]
        //public List<UEAppsSetTelebetTranFundConfirmData> pUEAppsSetTelebetTranFundConfirmData { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetTransferCentreData")]
        public List<SFAppsSetTransferCentreData> pSFAppsSetTransferCentreData { get; set; }

        //[JsonProperty(PropertyName = "sfAppsSetTransferCentrePreview")]
        //public List<SFAppsSetTransferCentrePreview> pSFAppsSetTransferCentrePreview { get; set; }

        //[JsonProperty(PropertyName = "ueAppsSetIVRData")]
        //public List<UEAppsSetIVRData> pUEAppsSetIVRData { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetAgentAuthData")]
        public List<SFAppsSetAgentAuthData> pSFAppsSetAgentAuthData { get; set; }

        //[JsonProperty(PropertyName = "ueAppsSetAuthAccessData")]
        //public List<UEAppsGetAuthPermissionDataModel> pUEAppsSetAuthAccessData { get; set; }


        //[JsonProperty(PropertyName = "ueAppsSetAgentWalletExchangeData")]
        //public List<UEAppsSetAgentWalletExchangeDataModel> pUEAppsSetAgentWalletExchangeData { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetPitRequestData")]
        public List<SFAppsSetPitRequestData> pSFAppsSetPitRequestData { get; set; }

        //[JsonProperty(PropertyName = "sfAppsSetAgentPrivatePermData")]
        //public List<SFAppsSetAgentPrivatePermData> pSFAppsSetAgentPrivatePermData { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetAgentPrivatePermData")]
        public List<SFAppsAgentAuthPermissionModel> pSFAppsSetAgentPrivatePermData { get; set; }

        [JsonProperty(PropertyName = "sfAppsSetPitRequestNonCheckInData")]
        public List<SFAppsSetPitRequestNonCheckInData> pSFAppsSetPitRequestNonCheckInData { get; set; }

        [JsonProperty(PropertyName = "sfAppsUpdateAgentAuthData")]
        public List<SFAppsUpdateAgentAuthData> pSFAppsUpdateAgentAuthData { get; set; }

        [JsonProperty(PropertyName = "sfAppsReportData")]
        public List<SFAppsReportData> pSFAppsReportData { get; set; }

    }



    public class SetRequestIdRp {
        [JsonProperty(PropertyName = "requestId")]
        public long RequestId { get; set; }

        [JsonProperty(PropertyName = "verifyDigits")]
        public string VerifyDigits { get; set; }

        [JsonProperty(PropertyName = "otpTimeoutSecond")]
        public long? OTPTimeoutSecond { get; set; }
    }

    public class SetRequestIdModel {
        public string LicenseKey { get; set; }

        public string RecType { get; set; }

        public string ProcessType { get; set; }

        public string AppsId { get; set; }

        public string DialCode { get; set; }

        public string Tel { get; set; }

        public string AgentCodeIn { get; set; }

        public string AgentCodeIn_Auth { get; set; }

        public string ReferGuid { get; set; }

        public string QueryStr { get; set; }

        public string PasswordType { get; set; }
    }

    public class SFAppsSetTransferCentreData {

        [JsonProperty(PropertyName = "langCd")]
        public string rclanguageCd { get; set; }

        [JsonProperty(PropertyName = "chatRoomId")]
        public string rcChatRoomId { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "cName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn_auth")]
        public string wAgentCodeIn_auth { get; set; }

        [JsonProperty(PropertyName = "cName_auth")]
        public string wCName_auth { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "subData")]
        public List<SFAppsSetTransferCentre_Sub_Data> Sub_Data { get; set; }

        public SFAppsSetTransferCentreData() {
            Sub_Data = new List<SFAppsSetTransferCentre_Sub_Data>();
        }
    }

    public class SFAppsSetTransferCentre_Sub_Data {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "cName")]
        public string wCName { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmount { get; set; }

        [JsonProperty(PropertyName = "location")]
        public string wLocation { get; set; }
    }

    //public class SFAppsSetTransferCentrePreview {
    //    [JsonProperty(PropertyName = "agentCodeIn")]
    //    public string wAgentCodeIn { get; set; }

    //    [JsonProperty(PropertyName = "currCode")]
    //    public string wCurrCode { get; set; }

    //    [JsonProperty(PropertyName = "amt")]
    //    public decimal wAmount { get; set; }

    //    [JsonProperty(PropertyName = "location")]
    //    public string wLocation { get; set; }
    //}

    public class SFAppsSetAgentAuthData {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }

        //[JsonProperty(PropertyName = "agentType")]
        //public string pAgentType { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string pAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pTelCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "idCardType")]
        public string pIdCardType { get; set; }

        [JsonProperty(PropertyName = "idCardNo")]
        public string pIdCardNo { get; set; }

        [JsonProperty(PropertyName = "idCardPhoto")]
        public string pIdCardPhoto { get; set; }

        [JsonProperty(PropertyName = "sex")]
        public char pSex { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLang { get; set; }

        [JsonProperty(PropertyName = "idExpireDate")]
        public System.DateTime? pIdExpireDate { get; set; }

        [JsonProperty(PropertyName = "subData")]
        public List<SFAppsGetAuthPermissionDataModel> Lst { get; set; }

        [JsonProperty(PropertyName = "agentPermission")]
        public List<SFAppsAgentAuthPermissionModel> PermissionLst { get; set; }

        public SFAppsSetAgentAuthData() {
            Lst = new List<SFAppsGetAuthPermissionDataModel>();
            PermissionLst = new List<SFAppsAgentAuthPermissionModel>();
        }

    }

    public class SFAppsGetAuthPermissionDataModel {
        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "value")]
        public string wValue { get; set; }
    }

    public class SFAppsAgentAuthPermissionModel {
        [JsonProperty(PropertyName = "permissions")]
        public string permissions { get; set; }
    }

    public class SFAppsSetPitRequestData {

        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long CustReferRID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustName { get; set; }

        [JsonProperty(PropertyName = "custTel")]
        public string CustTel { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "recStatus")]
        public string RecStatus { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string ResponseRemark { get; set; }

        [JsonProperty(PropertyName = "ivrPwd")]
        public string IVRPwd { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "importRid")]
        public long ImportRID { get; set; }

        [JsonProperty(PropertyName = "ivrType")]
        public string IVRType { get; set; }

        [JsonProperty(PropertyName = "appointmentDt")]
        public DateTime AppointmentDT { get; set; }

        [JsonProperty(PropertyName = "requestID")]
        public long RequestID { get; set; }

        [JsonProperty(PropertyName = "tableTranRID")]
        public long TableTranRID { get; set; }

        [JsonProperty(PropertyName = "appointmentCode")]
        public string AppointmentCode { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "appointmentContent")]
        public string AppointmentContent { get; set; }

        [JsonProperty(PropertyName = "loginAgentCodeIn")]
        public long LoginAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

        public SFAppsSetPitRequestData() {
            this.UpdDT = DateTime.Now;
            this.RowID = 0;
            this.TableTranRID = 0;
        }
    }

    public class SetPitRequestApiActionModel {

        public long RowID { get; set; }
        public int CompNo { get; set; }
        public string CageCodeIn { get; set; }
        public string AgentCodeIn { get; set; }

        public string AuthAgentCodeIn { get; set; }
        public long CustReferRID { get; set; }
        public string CustName { get; set; }
        public string CustTel { get; set; }
        public string TranType { get; set; }
        public string RecStatus { get; set; }
        public string ResponseRemark { get; set; }
        public string IVRPwd { get; set; }
        public int SeqNo { get; set; }
        public long ImportRID { get; set; }
        public string IVRType { get; set; }
        public DateTime AppointmentDT { get; set; }
        public long RequestID { get; set; }
        public long TableTranRID { get; set; }
        public string AppointmentCode { get; set; }
        public string Title { get; set; }
        public string AppointmentContent { get; set; }
        public string CurrCode { get; set; }
        public decimal Amt { get; set; }
        public string LoginAppAgentCodeIn { get; set; }
        public long UpdBy { get; set; }
        public DateTime UpdDT { get; set; }
        public string AgentName { get; set; }
    }

    public class SetPitRequestApiActionReturnModel {
        public string UUID { get; set; }
        public long RowID { get; set; }
    }

    public class SFAppsSetPitRequestBaseModel {
        [JsonProperty(PropertyName = "testMode")]
        public int TestMode { get; set; }

        [JsonProperty(PropertyName = "nonceToken")]
        public string NonceToken { get; set; }
    }

    public class SFAppsSetAgentPrivatePermData {


        //[JsonProperty(PropertyName = "dialCode")]
        //public string pTelCode { get; set; }

        //[JsonProperty(PropertyName = "tel")]
        //public string pTel { get; set; }

        [JsonProperty(PropertyName = "agentPermission")]
        public List<SFAppsAgentAuthPermissionModel> PermissionLst { get; set; }

        public SFAppsSetAgentPrivatePermData() {
            PermissionLst = new List<SFAppsAgentAuthPermissionModel>();
        }

    }

    public class SFAppsSetPitRequestNonCheckInData {
        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "appointmentDt")]
        public DateTime AppointmentDT { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }
    }

    public class SFAppsUpdateAgentAuthData {

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }

        [JsonProperty(PropertyName = "authIdentity")]
        public string pAuthIdentity { get; set; }

        [JsonProperty(PropertyName = "telData")]
        public List<SFAppsUpdateUsrSMSTelDataModel> TelLst { get; set; }


        [JsonProperty(PropertyName = "agentPermission")]
        public List<SFAppsAgentAuthPermissionModel> PermissionLst { get; set; }

        public SFAppsUpdateAgentAuthData() {
            TelLst = new List<SFAppsUpdateUsrSMSTelDataModel>();
            PermissionLst = new List<SFAppsAgentAuthPermissionModel>();
        }

    }

    public class SFAppsUpdateUsrSMSTelDataModel {
        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "dialCode")]
        public string pDialCode { get; set; }

        [JsonProperty(PropertyName = "tel")]
        public string pTel { get; set; }

        [JsonProperty(PropertyName = "recordState")]
        public string RecordState { get; set; }
    }

    public class SFAppsReportData {
        [JsonProperty(PropertyName = "reportName")]
        public string ReportName { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "date")]
        public DateTime? pDate { get; set; }

        [JsonProperty(PropertyName = "returnType")]
        public string pReturnType { get; set; }

        [JsonProperty(PropertyName = "markerType")]
        public string pMarkerType { get; set; }

        [JsonProperty(PropertyName = "showOverdueOnly")]
        public string pShowOverdueOnly { get; set; }

        [JsonProperty(PropertyName = "includeDown")]
        public string pIncludeDown { get; set; }

        [JsonProperty(PropertyName = "compNoStr")]
        public string pCompNoStr { get; set; }

        [JsonProperty(PropertyName = "language")]
        public string pLanguage { get; set; }

        [JsonProperty(PropertyName = "fromDate")]
        public DateTime? pDateFrom { get; set; }

        [JsonProperty(PropertyName = "toDate")]
        public DateTime? pDateTo { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "period")]
        public string pPeriod { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string pCurrCode { get; set; }

        //[JsonProperty(PropertyName = "fromDate")]
        public DateTime? pFDate { get; set; }

        //[JsonProperty(PropertyName = "toDate")]
        public DateTime? pTDate { get; set; }

        public SFAppsReportData() {
            this.pDate = DateTime.MinValue;
            this.pCompNoStr = "0";
            this.pCompNo = 0;
            this.pDateFrom = DateTime.MinValue;
            this.pDateTo = DateTime.MinValue;
            this.pFDate = DateTime.MinValue;
            this.pTDate = DateTime.MinValue;
        }
    }
}
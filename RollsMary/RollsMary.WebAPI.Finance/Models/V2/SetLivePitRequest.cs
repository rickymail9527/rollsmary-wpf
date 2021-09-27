using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {

    public class SetLivePitRequestRt : BaseRt {
        [JsonProperty(PropertyName = "createAgentCodeIn")]
        public string pCreateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "createAgentDialCode")]
        public string pCreateDialCode { get; set; }

        [JsonProperty(PropertyName = "createAgentTel")]
        public string pCreateTel { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string pTitle { get; set; }

        [JsonProperty(PropertyName = "captchaID")]
        public string pCaptchaID { get; set; }

        [JsonProperty(PropertyName = "captchaText")]
        public string pCaptchaText { get; set; }

        [JsonProperty(PropertyName = "livePitRequestList")]
        public List<LivePitRequestModel> pLivePitRequestList { get; set; }

    }

    public class LivePitRequestModel {

        [JsonProperty(PropertyName = "rowID")]
        public long wRowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string wAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string wAuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string wAgentName { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int wCompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string wCageCodeIn { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long wCustReferRID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string wCustName { get; set; }

        [JsonProperty(PropertyName = "custTel")]
        public string wCustTel { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string wTranType { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public int wSeqNo { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string wResponseRemark { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string wCurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal wAmt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long wUpdBy { get; set; }

        [JsonProperty(PropertyName = "loginAgentCodeIn")]
        public long wLoginAgentCodeIn { get; set; }




        public LivePitRequestModel() {
            this.wRowID = 0;
        }
    }


    public class DataLivePitRequestModel {

        public long wRowID { get; set; }

        public string wQRCodeID { get; set; }

        public string wRequestType { get; set; }

        public string wCreateAgentCodeIn { get; set; }

        public string wCreateDialCode { get; set; }


        public string wCreateTel { get; set; }

        public string wAgentCodeIn { get; set; }

        public string wAgentName { get; set; }

        public int wCompNo { get; set; }

        public string wCageCodeIn { get; set; }

        public long wCustReferRID { get; set; }

        public string wCustName { get; set; }


        public string wCustTel { get; set; }

        public string wTranType { get; set; }

        public int wSeqNo { get; set; }

        public long wTableTranRID { get; set; }

        public string wShowType { get; set; }

        public string wResponseRemark { get; set; }

        public string wAppointmentCode { get; set; }


        public DateTime wAppointmentDT { get; set; }

        public long wRequestID { get; set; }

        public string wAuthAgentCodeIn { get; set; }

        public string wIVRType { get; set; }

        public string wIVRPwd { get; set; }

        public string wUUID { get; set; }

        public string wImportUUID { get; set; }

        public string wTicketNumber { get; set; }

        public string wTitle { get; set; }

        public string wCurrCode { get; set; }

        public decimal wAmt { get; set; }

        public long wUpdBy { get; set; }

        public long wLoginAppAgentCodeIn { get; set; }
    }

    public class SetLivePitRequestRp {
        //[JsonProperty(PropertyName = "qrCode")]
        //public byte[] qrCode { get; set; }

        [JsonProperty(PropertyName = "qrCodeStr")]
        public string qrCodeStr { get; set; }

        private List<LivePitRequestRecordsModel> _Lst = new List<LivePitRequestRecordsModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<LivePitRequestRecordsModel> Lst { get { return _Lst; } set { _Lst = value; } }
    }

    public class LivePitRequestRecordsModel {

        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "createAgentCodeIn")]
        public string CreateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "createAgentDialCode")]
        public string CreateDialCode { get; set; }

        [JsonProperty(PropertyName = "createAgentTel")]
        public string CreateTel { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "authAgentCodeIn")]
        public string AuthAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long CustReferRID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustName { get; set; }

        [JsonProperty(PropertyName = "custTel")]
        public string CustTel { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string ResponseRemark { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "loginAgentCodeIn")]
        public long LoginAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "appointmentCode")]
        public string AppointmentCode { get; set; }

    }

}
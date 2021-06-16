using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V1 {
    public class GetLivePitRequestDtlRt {
        [JsonProperty(PropertyName = "uuid")]
        public string pUUID { get; set; }
    }

    public class GetLivePitRequestDtlRp {

        //[JsonProperty(PropertyName = "qrCode")]
        //public byte[] qrCode { get; set; }

        [JsonProperty(PropertyName = "qrCodeStr")]
        public string qrCodeStr { get; set; }

        private List<LivePitRequestDtlModel> _DataLst = new List<LivePitRequestDtlModel>();
        [JsonProperty(PropertyName = "dataList")]
        public List<LivePitRequestDtlModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class LivePitRequestDtlModel {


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

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentName { get; set; }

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

        [JsonProperty(PropertyName = "tableTranRID")]
        public long TableTranRID { get; set; }

    }

}
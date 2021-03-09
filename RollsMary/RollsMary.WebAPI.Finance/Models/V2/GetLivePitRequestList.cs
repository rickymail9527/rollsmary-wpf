using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetLivePitRequestListRt : BaseRt {

        //[JsonProperty(PropertyName = "agentCodeIn")]
        //public string pAgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "custAgentCodeIn")]
        //public long pCustReferRID { get; set; }

        [JsonProperty(PropertyName = "createAgentCodeIn")]
        public string pCreateAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "createAgentDialCode")]
        public string pCreateDialCode { get; set; }

        [JsonProperty(PropertyName = "createAgentTel")]
        public string pCreateTel { get; set; }

        [JsonProperty(PropertyName = "top")]
        public int pTop { get; set; }

        [JsonProperty(PropertyName = "startDate")]
        public DateTime pStartDate { get; set; }

        [JsonProperty(PropertyName = "endDate")]
        public DateTime pEndDate { get; set; }

        public GetLivePitRequestListRt() {
            this.pTop = 20;
            this.pStartDate = DateTime.MinValue;
            this.pEndDate = DateTime.MaxValue;
        }


    }

    public class GetLivePitRequestListRp {
        private List<LivePitRequestListModel> _DataLst = new List<LivePitRequestListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<LivePitRequestListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class LivePitRequestListModel {

        //[JsonProperty(PropertyName = "rowID")]
        //public long RowID { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "compNo")]
        //public int CompNo { get; set; }

        //[JsonProperty(PropertyName = "cageCodeIn")]
        //public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long? CustReferRID { get; set; }

        //[JsonProperty(PropertyName = "custCName")]
        //public string CustName { get; set; }

        //[JsonProperty(PropertyName = "custTel")]
        //public string CustTel { get; set; }

        //[JsonProperty(PropertyName = "tranType")]
        //public string TranType { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string ResponseRemark { get; set; }

        //[JsonProperty(PropertyName = "appointmentCode")]
        //public string AppointmentCode { get; set; }

        //[JsonProperty(PropertyName = "currCode")]
        //public string CurrCode { get; set; }

        //[JsonProperty(PropertyName = "amt")]
        //public decimal Amt { get; set; }

        //[JsonProperty(PropertyName = "updBy")]
        //public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "updDT")]
        public DateTime? UpdDT { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        private List<LivePitRequest_ServiceLstModel> _ServiceLst = new List<LivePitRequest_ServiceLstModel>();

        [JsonProperty(PropertyName = "serviceLst")]
        public List<LivePitRequest_ServiceLstModel> ServiceLst { get { return _ServiceLst; } set { _ServiceLst = value; } }

    }

    public class LivePitRequest_ServiceLstModel {

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amt { get; set; }

        [JsonProperty(PropertyName = "appointmentCode")]
        public string AppointmentCode { get; set; }
    }
}
using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAppointmentPitRequestListRt : BaseRt {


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

        public GetAppointmentPitRequestListRt() {
            this.pTop = 20;
            this.pStartDate = DateTime.MinValue;
            this.pEndDate = DateTime.MaxValue;
        }

    }

    public class GetAppointmentPitRequestListRp {
        private List<AppointmentPitRequestListModel> _DataLst = new List<AppointmentPitRequestListModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AppointmentPitRequestListModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class AppointmentPitRequestListModel {

        //[JsonProperty(PropertyName = "rowID")]
        //public long RowID { get; set; }

        //[JsonProperty(PropertyName = "compNo")]
        //public int CompNo { get; set; }

        [JsonProperty(PropertyName = "compCName")]
        public string CompCName { get; set; }

        //[JsonProperty(PropertyName = "cageCodeIn")]
        //public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "ticketNum")]
        public string TicketNumber { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long CustReferRID { get; set; }

        //[JsonProperty(PropertyName = "custCName")]
        //public string CustName { get; set; }

        //[JsonProperty(PropertyName = "custTel")]
        //public string CustTel { get; set; }

        //[JsonProperty(PropertyName = "tranType")]
        //public string TranType { get; set; }

        //[JsonProperty(PropertyName = "remarks")]
        //public string ResponseRemark { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        //[JsonProperty(PropertyName = "seqNo")]
        //public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "appointmentDt")]
        public DateTime AppointmentDT { get; set; }

        //[JsonProperty(PropertyName = "appointmentCode")]
        //public string AppointmentCode { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        //[JsonProperty(PropertyName = "appointmentContent")]
        //public string AppointmentContent { get; set; }

        //[JsonProperty(PropertyName = "loginAppAgentCodeIn")]
        //public string LoginAppAgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "currCode")]
        //public string CurrCode { get; set; }

        //[JsonProperty(PropertyName = "amt")]
        //public decimal Amt { get; set; }

        //[JsonProperty(PropertyName = "updBy")]
        //public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }

        //[JsonProperty(PropertyName = "status")]
        //public char RecStatus { get; set; }

        [JsonProperty(PropertyName = "status")]
        public string RequestStatus { get; set; }

        private List<AppPitRequest_ServiceListModel> _ServiceList = new List<AppPitRequest_ServiceListModel>();

        [JsonProperty(PropertyName = "serviceList")]
        public List<AppPitRequest_ServiceListModel> ServiceList { get { return _ServiceList; } set { _ServiceList = value; } }

    }

    public class AppPitRequest_ServiceListModel {

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "appointmentCode")]
        public string AppointmentCode { get; set; }
    }

}
using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.Finance.Models.V2 {
    public class GetAppointmentPitRequestDtlRt : BaseRt {
        [JsonProperty(PropertyName = "uuid")]
        public string pUUID { get; set; }
    }

    public class GetAppointmentPitRequestDtlRp {
        private List<AppointmentPitRequestDtlModel> _DataLst = new List<AppointmentPitRequestDtlModel>();

        [JsonProperty(PropertyName = "dataList")]
        public List<AppointmentPitRequestDtlModel> DataLst { get { return _DataLst; } set { _DataLst = value; } }
    }

    public class AppointmentPitRequestDtlModel {


        [JsonProperty(PropertyName = "rowID")]
        public long RowID { get; set; }

        [JsonProperty(PropertyName = "compNo")]
        public int CompNo { get; set; }

        [JsonProperty(PropertyName = "cageCodeIn")]
        public string CageCodeIn { get; set; }

        [JsonProperty(PropertyName = "ticketNum")]
        public string TicketNumber { get; set; }

        [JsonProperty(PropertyName = "agentCodeIn")]
        public string AgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCode")]
        public string AgentCode { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string AgentCode_Display { get; set; }

        [JsonProperty(PropertyName = "agentCName")]
        public string AgentCName { get; set; }

        //[JsonProperty(PropertyName = "authAgentCodeIn")]
        //public string AuthAgentCodeIn { get; set; }

        //[JsonProperty(PropertyName = "authAgentCode")]
        //public string AuthAgentCode { get; set; }

        //[JsonProperty(PropertyName = "authAgentCName")]
        //public string AuthAgentCName { get; set; }

        [JsonProperty(PropertyName = "custAgentCodeIn")]
        public long CustReferRID { get; set; }

        [JsonProperty(PropertyName = "custCName")]
        public string CustName { get; set; }

        //[JsonProperty(PropertyName = "custTel")]
        //public string CustTel { get; set; }

        [JsonProperty(PropertyName = "tranType")]
        public string TranType { get; set; }

        [JsonProperty(PropertyName = "remarks")]
        public string ResponseRemark { get; set; }

        [JsonProperty(PropertyName = "uuid")]
        public string UUID { get; set; }

        [JsonProperty(PropertyName = "seqNo")]
        public int SeqNo { get; set; }

        [JsonProperty(PropertyName = "appointmentDt")]
        public DateTime AppointmentDT { get; set; }

        [JsonProperty(PropertyName = "appointmentCode")]
        public string AppointmentCode { get; set; }

        [JsonProperty(PropertyName = "title")]
        public string Title { get; set; }

        //[JsonProperty(PropertyName = "appointmentContent")]
        //public string AppointmentContent { get; set; }

        [JsonProperty(PropertyName = "loginAppAgentCodeIn")]
        public string LoginAppAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "currCode")]
        public string CurrCode { get; set; }

        [JsonProperty(PropertyName = "amt")]
        public decimal Amt { get; set; }

        [JsonProperty(PropertyName = "updBy")]
        public long UpdBy { get; set; }

        [JsonProperty(PropertyName = "updDT")]
        public DateTime UpdDT { get; set; }

        [JsonProperty(PropertyName = "roomType")]
        public string RoomType { get; set; }

        [JsonProperty(PropertyName = "custDialCode")]
        public string DialCode { get; set; }

        [JsonProperty(PropertyName = "custPhoneNo")]
        public string PhoneNo { get; set; }

        [JsonProperty(PropertyName = "tableTranRID")]
        public long TableTranRID { get; set; }

        [JsonProperty(PropertyName = "roomCName")]
        public string wRoomCName { get; set; }

        [JsonProperty(PropertyName = "tableCName")]
        public string wTableCName { get; set; }
    }

}
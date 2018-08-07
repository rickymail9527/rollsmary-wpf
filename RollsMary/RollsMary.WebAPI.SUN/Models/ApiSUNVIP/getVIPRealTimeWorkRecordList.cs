using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    public class getVIPRealTimeWorkRecordListRt {
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }

        [JsonProperty(PropertyName = "rowid")]
        public long? pRowID { get; set; }

    }

    public class getVIPRealTimeWorkRecordListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<VIPRealTimeWorkRecordListResultDataModel> wResult { get; set; }
    }

    public class VIPRealTimeWorkRecordListResultDataModel {
        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime wRecordDatetime { get; set; }

        [JsonProperty(PropertyName = "rowid")]
        public long? wRowID { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "typeName")]
        public string wTypeName { get; set; }

        [JsonProperty(PropertyName = "break")]
        public Break wBreak { get; set; }

        [JsonProperty(PropertyName = "attendance")]
        public Attendance wAttendance { get; set; }

        [JsonProperty(PropertyName = "move")]
        public Move wMove { get; set; }

        [JsonProperty(PropertyName = "nonAgentJob")]
        public NonAgentJob wNonAgentJob { get; set; }

        [JsonProperty(PropertyName = "meet")]
        public Meet wMeet { get; set; }

        [JsonProperty(PropertyName = "other")]
        public Other wOther { get; set; }

        [JsonProperty(PropertyName = "24hr")]
        public TwentyFourHr wTwentyFourHr { get; set; }

        [JsonProperty(PropertyName = "onsite")]
        public Onsite wOnsite { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLstDetailDataModel> wStaffLst { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long wUpdUsrId { get; set; }

        [JsonProperty(PropertyName = "updUsrEmpNo")]
        public string wUpdUsrEmpNo { get; set; }

        [JsonProperty(PropertyName = "updUsrCName")]
        public string wUpdUsrCName { get; set; }

        [JsonProperty(PropertyName = "updUsrEName")]
        public string wUpdUsrEName { get; set; }


    }


    public class getVIPLiveStaffMonitorListRt {

        [JsonProperty(PropertyName = "usrId")]
        public long? pUsrID { get; set; }
    }

    public class getVIPLiveStaffMonitorListRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public List<VIPLiveStaffMonitorListResultDataModel> wResult { get; set; }
    }

    public class VIPLiveStaffMonitorListResultDataModel {
        [JsonProperty(PropertyName = "recordDatetime")]
        public DateTime wRecordDatetime { get; set; }

        [JsonProperty(PropertyName = "usrId")]
        public long wUsrRId { get; set; }

        [JsonProperty(PropertyName = "usrEmpNo")]
        public string wUsrId { get; set; }

        [JsonProperty(PropertyName = "usrCName")]
        public string wUsrCName { get; set; }

        [JsonProperty(PropertyName = "usrEName")]
        public string wUsrName { get; set; }

        [JsonProperty(PropertyName = "isOnDuty")]
        public string wIsOnDuty { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string wType { get; set; }

        [JsonProperty(PropertyName = "TypeName")]

        public string wTypeName { get; set; }


        [JsonProperty(PropertyName = "break")]
        public Break wBreak { get; set; }

        [JsonProperty(PropertyName = "attendance")]
        public Attendance wAttendance { get; set; }

        [JsonProperty(PropertyName = "move")]
        public Move wMove { get; set; }

        [JsonProperty(PropertyName = "nonAgentJob")]
        public NonAgentJob wNonAgentJob { get; set; }

        [JsonProperty(PropertyName = "meet")]
        public Meet wMeet { get; set; }

        [JsonProperty(PropertyName = "other")]
        public Other wOther { get; set; }

        [JsonProperty(PropertyName = "24hr")]
        public TwentyFourHr wTwentyFourHr { get; set; }

        [JsonProperty(PropertyName = "onsite")]
        public Onsite wOnsite { get; set; }
    }

}
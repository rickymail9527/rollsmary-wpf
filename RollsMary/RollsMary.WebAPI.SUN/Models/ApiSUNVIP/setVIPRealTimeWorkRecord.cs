using Newtonsoft.Json;
using System;
using System.Collections.Generic;

namespace RollsMary.WebAPI.SUN.Models.ApiSUNVIP {
    public class setVIPRealTimeWorkRecordRt {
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

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "break")]
        public Break pBreak { get; set; }

        [JsonProperty(PropertyName = "attendance")]
        public Attendance pAttendance { get; set; }

        [JsonProperty(PropertyName = "move")]
        public Move pMove { get; set; }

        [JsonProperty(PropertyName = "nonAgentJob")]
        public NonAgentJob pNonAgentJob { get; set; }

        [JsonProperty(PropertyName = "meet")]
        public Meet pMeet { get; set; }

        [JsonProperty(PropertyName = "other")]
        public Other pOther { get; set; }

        [JsonProperty(PropertyName = "24hr")]
        public TwentyFourHr pTwentyFourHr { get; set; }

        [JsonProperty(PropertyName = "onsite")]
        public Onsite pOnsite { get; set; }

        [JsonProperty(PropertyName = "staffList")]
        public List<StaffLst> pStaffLst { get; set; }

        [JsonProperty(PropertyName = "updUsrId")]
        public long pUpdUsrId { get; set; }

    }

    public class setVIPRealTimeWorkRecordRp : SUNMDApiResponseBase {
        [JsonProperty(PropertyName = "result")]
        public ResultDataModel wResult { get; set; }
    }

    #region Related Model
    public class Break {
        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }

        [JsonProperty(PropertyName = "typeName")]
        public string pTypeName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class Attendance {
        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string pCompCName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class Move {
        [JsonProperty(PropertyName = "locationType")]
        public string pLocationType { get; set; }

        [JsonProperty(PropertyName = "locationCompNo")]
        public int pLocationCompNo { get; set; }

        [JsonProperty(PropertyName = "locationName")]
        public string pLocationName { get; set; }

        [JsonProperty(PropertyName = "toLocationType")]
        public string pToLocationType { get; set; }

        [JsonProperty(PropertyName = "toLocationCompNo")]
        public int pToLocationCompNo { get; set; }

        [JsonProperty(PropertyName = "toLocationName")]
        public string pToLocationName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class NonAgentJob {
        [JsonProperty(PropertyName = "locationType")]
        public string pLocationType { get; set; }

        [JsonProperty(PropertyName = "locationCompNo")]
        public int pLocationCompNo { get; set; }

        [JsonProperty(PropertyName = "locationName")]
        public string pLocationName { get; set; }

        [JsonProperty(PropertyName = "type")]
        public string pType { get; set; }
        [JsonProperty(PropertyName = "typeName")]
        public string pTypeName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class Meet {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }

        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string pAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class Other {
        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class TwentyFourHr {
        [JsonProperty(PropertyName = "agentCodeIn")]
        public string pAgentCodeIn { get; set; }
        [JsonProperty(PropertyName = "agentCodeDisplay")]
        public string pAgentCodeDisplay { get; set; }

        [JsonProperty(PropertyName = "name")]
        public string pName { get; set; }

        [JsonProperty(PropertyName = "nickName")]
        public string pNickName { get; set; }

        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }
    }

    public class Onsite {
        [JsonProperty(PropertyName = "compNo")]
        public int pCompNo { get; set; }

        [JsonProperty(PropertyName = "compName")]
        public string pCompCName { get; set; }


        [JsonProperty(PropertyName = "remark")]
        public string pRemark { get; set; }

    }

    public class StaffLst {
        [JsonProperty(PropertyName = "usrId")]
        public long wUsrID { get; set; }
    }
    #endregion


}
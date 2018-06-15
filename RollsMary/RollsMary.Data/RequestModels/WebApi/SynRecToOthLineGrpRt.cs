using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class SynRecToOthLineGrpRt : BaseListRt {

        [DataMember]
        public int? pCompMainNo { get; set; }

        [DataMember]
        public string pTableName { get; set; }

        [DataMember]
        public long? pRowId { get; set; }

        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        public string pAgentLineGrp { get; set; }

        [DataMember]
        public string pSyncType { get; set; }

        [DataMember]
        public bool? pIsPostNow { get; set; }

        [DataMember]
        public int? pErrCode { get; set; }

        [DataMember]
        public string pErrMsg { get; set; }
    }
}
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetVLineSyncLogUpdateRt : BaseListRt {

        [DataMember]
        public string pRowIDs { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}
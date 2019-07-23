using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Others {

    [DataContract]
    public class GetRollingDaily_FilterListRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }

        [DataMember]
        public string pLineGrp { get; set; }
    }
}
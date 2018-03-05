using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetLookUpLstRt : BaseListRt {

        [DataMember]
        public string wType { get; set; }

        [DataMember]
        public string wLineGrp { get; set; }
    }
}
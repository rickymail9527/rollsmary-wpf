using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetCompTableRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pStatus { get; set; }
    }
}
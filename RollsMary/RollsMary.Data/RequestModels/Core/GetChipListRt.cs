using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetChipListRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }
    }
}
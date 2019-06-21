using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {

    [DataContract]
    public class GetChipListRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }
    }
}
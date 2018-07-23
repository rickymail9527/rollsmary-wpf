using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class GetRollTypeRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }
    }
}

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class GetChip_ByLocationRt : BaseListRt {

        [DataMember]
        public string pLocation { get; set; }
    }
}

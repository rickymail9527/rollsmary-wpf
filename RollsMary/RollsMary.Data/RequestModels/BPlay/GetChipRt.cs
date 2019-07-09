using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class GetChipRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        //[DataMember]
        //public string pCageCodeIn { get; set; }
    }
}

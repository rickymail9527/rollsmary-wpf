using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class GetChipRt : BaseListRt {

        [DataMember]
        public int? pCompNo { get; set; }

        //[DataMember]
        //public string pCageCodeIn { get; set; }
    }
}
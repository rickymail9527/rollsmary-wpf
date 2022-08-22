using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    public class GetChipTranMapping_ByChipTranRIDRt : BaseListRt {

        [DataMember]
        public long pChipTranRID { get; set; }

        [DataMember]
        public string pType { get; set; }
    }
}

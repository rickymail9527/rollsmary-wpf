using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetOperateTranDtl_PLACE_CntRt : BaseListRt {
        [DataMember]
        public int pCompNo { get; set; }
    }
}

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetBPlayTranDtl_BaseRt : BaseListRt {

        [DataMember]
        public string pBPlayTranRefNo { get; set; }
    }
}
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetRollTranDtlByTranRt : BaseListRt {

        [DataMember]
        public string pTranNo { get; set; }
    }
}
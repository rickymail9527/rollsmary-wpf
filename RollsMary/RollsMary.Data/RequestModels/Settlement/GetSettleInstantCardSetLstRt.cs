using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    public class GetSettleInstantCardSetLstRt : BaseListRt {

        [DataMember]
        public string pType { get; set; }

    }
}

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {

    [DataContract]
    public class SetEasyBetMthEndSettleRt : BaseListRt {

        [DataMember]
        public string pYearMth { get; set; }

        [DataMember]
        public long? pUpdBy { get; set; }

    }
}
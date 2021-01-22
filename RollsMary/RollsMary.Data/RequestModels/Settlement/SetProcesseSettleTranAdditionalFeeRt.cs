using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Settlement {
    [DataContract]
    public class SetProcesseSettleTranAdditionalFeeRt : BaseListRt {
        [DataMember]
        public string pActionType { get; set; }

        [DataMember]
        public string pJsonData { get; set; }
    }
}

using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteSummary_AmountRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }
    }
}
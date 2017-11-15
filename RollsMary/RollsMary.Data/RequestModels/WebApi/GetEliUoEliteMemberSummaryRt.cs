using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteMemberSummaryRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }
    }
}
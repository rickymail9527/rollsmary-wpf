using RollsMary.Data.DataContext.MarketingContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Marketing {

    [DataContract]
    public class GetAgentByAgentCodeUCRp_MD : BaseListRp {

        [DataMember]
        public GetAgentByAgentCode_UserControl_MDResult mAgentData { get; set; }
    }
}
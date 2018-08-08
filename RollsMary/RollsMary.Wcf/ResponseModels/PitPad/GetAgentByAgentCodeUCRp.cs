using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetAgentByAgentCodeUCRp : BaseListRp {

        [DataMember]
        public GetAgentByAgentCode_UserControlResult mAgentData { get; set; }
    }
}
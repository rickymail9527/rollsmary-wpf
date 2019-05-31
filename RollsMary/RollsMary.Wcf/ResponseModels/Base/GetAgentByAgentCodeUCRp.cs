using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentByAgentCodeUCRp : BaseListRp {

        [DataMember]
        public GetAgentByAgentCode_UserControlResult mAgentData { get; set; }
    }
}
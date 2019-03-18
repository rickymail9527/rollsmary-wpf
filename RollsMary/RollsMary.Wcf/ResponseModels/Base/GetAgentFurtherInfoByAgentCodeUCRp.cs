using RollsMary.Data.DataContext.BaseContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Base {

    [DataContract]
    public class GetAgentFurtherInfoByAgentCodeUCRp : BaseListRp {

        [DataMember]
        public GetAgentFurtherInfoByAgentCode_UserControlResult mAgentFurtherData { get; set; }
    }
}
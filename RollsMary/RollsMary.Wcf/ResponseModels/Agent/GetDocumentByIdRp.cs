using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class GetDocumentByIdRp : BaseRp {

        [DataMember]
        public GetDocumentByIdResult wRtn { get; set; }

    }
}
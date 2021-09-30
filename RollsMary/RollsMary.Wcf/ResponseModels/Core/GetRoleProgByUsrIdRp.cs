using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {
    [DataContract]
    public class GetRoleProgByUsrIdRp : BaseRp {
        [DataMember]
        public GetRoleProgByUsrIdResult wLst { get; set; }
    }
}
using System.Runtime.Serialization;

namespace RollsMary.Data.DataContext.MasterContext {

    public partial class GetRole_ByRowIDResult {

        [DataMember]
        public long? wCloneRoleRid { get; set; }
    }
}
using RollsMary.Data.DataContext.AgentContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Agent {

    [DataContract]
    public class MergeRoveTranRp : BaseRp {

        [DataMember]
        public long RowID { get; set; }
    }
}
using RollsMary.Data.DataContext.SettlementContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Settlement {
    [DataContract]
    public class SetPenaltyCentreRp : BaseRp {
        [DataMember]
        public SetPenaltyCentreResult wResult { get; set; }
    }
}
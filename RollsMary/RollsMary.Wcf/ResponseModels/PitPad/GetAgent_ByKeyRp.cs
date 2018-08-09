using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetAgent_ByKeyRp : BaseRp {

        [DataMember]
        public GetAgent_ByKeyResult wResult { get; set; }
    }
}
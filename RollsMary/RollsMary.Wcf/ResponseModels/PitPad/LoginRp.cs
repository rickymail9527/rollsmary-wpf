using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class LoginRp : BaseRp {
        [DataMember]
        public ProcessLogin_PitPadResult ProcessLogin { get; set; }
    }
}
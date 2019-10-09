using RollsMary.Data.DataContext.PitPadContext;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.PitPad {

    [DataContract]
    public class GetLoginInfoRp : BaseRp {

        [DataMember]
        public GetLoginInfoResult mLoginInfo { get; set; }
    }
}
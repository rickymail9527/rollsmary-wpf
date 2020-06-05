using System.Runtime.Serialization;
using RollsMary.Data.DataContext.CoreContext;

namespace RollsMary.Wcf.ResponseModels.Core {

    [DataContract]
    public class GetLoginInfoRp : BaseRp {

        [DataMember]
        public GetLoginInfoResult mLoginInfo { get; set; }
    }
}
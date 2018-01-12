using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetUsrByActionCodeRt : BaseListRt {

        [DataMember]
        public string pActionCode { get; set; }
    }
}
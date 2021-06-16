using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Master {

    [DataContract]
    public class GetUsrCheck_ADAccountRt : BaseListRt {

        [DataMember]
        public string pADAccount { get; set; }
    }
}
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class GetEliUoEliteGiftListRt : BaseListRt {

        [DataMember]
        public string pEliteCodeIn { get; set; }
    }
}
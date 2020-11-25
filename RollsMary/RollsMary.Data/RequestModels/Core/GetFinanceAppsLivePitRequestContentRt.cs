using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetFinanceAppsLivePitRequestContentRt : BaseListRt {

        [DataMember]
        public string pQRCodeID { get; set; }
    }
}
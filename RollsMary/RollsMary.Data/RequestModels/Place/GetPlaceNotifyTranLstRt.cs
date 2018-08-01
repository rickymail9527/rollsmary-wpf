using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetPlaceNotifyTranLstRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }
    }
}
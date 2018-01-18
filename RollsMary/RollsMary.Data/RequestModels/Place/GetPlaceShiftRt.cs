using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class GetPlaceShiftRt : BaseListRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }
        public string pCageCodeIn { get; set; }
    }
}
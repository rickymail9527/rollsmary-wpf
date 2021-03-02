using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {

    [DataContract]
    public class SetPlaceShiftRt : BaseRt {

        [DataMember]
        public System.Nullable<int> pCompNo { get; set; }

        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public System.Nullable<long> pUpdBy { get; set; }
    }
}
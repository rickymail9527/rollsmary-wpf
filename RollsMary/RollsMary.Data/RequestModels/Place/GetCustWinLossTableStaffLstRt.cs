using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetCustWinLossTableStaffLstRt : BaseRt {

        [DataMember]
        public int pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }

        [DataMember]
        public char pStatus { get; set; }

        [DataMember]
        public string pSort { get; set; }

        [DataMember]
        public int pPageNum { get; set; }

        [DataMember]
        public int pPageSize { get; set; }
    }
}

using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Place {
    [DataContract]
    public class GetMDContactNotesLstRt : BaseRt {
        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pYearMth { get; set; }
    }
}

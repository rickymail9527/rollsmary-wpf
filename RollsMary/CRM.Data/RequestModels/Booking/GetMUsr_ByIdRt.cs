using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Booking {

    [DataContract]
    public class GetMUsr_ByIdRt : BaseRt {
        [DataMember]
        public long pRowId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}

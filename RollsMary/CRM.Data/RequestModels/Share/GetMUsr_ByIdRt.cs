using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace CRM.Data.RequestModels.Share {
    [DataContract]
    public class GetMUsr_ByIdRt : BaseRt {
        [DataMember]
        public Int64 pRowId { get; set; }

        [DataMember]
        public string pLangCd { get; set; }
    }
}

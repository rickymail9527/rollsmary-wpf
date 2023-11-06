using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetDataWithStoredProcedureRt_Base : BaseRt {

        [DataMember]
        public string pName { get; set; }

        [DataMember]
        public long pRowID { get; set; }
    }
}
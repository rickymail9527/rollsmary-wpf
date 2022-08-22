using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {

    [DataContract]
    public class GetIOUTran_ByRowID_StoreRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}
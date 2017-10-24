using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Marker {

    [DataContract]
    public class GetIOUTran_Count_WithSameRefNoRt : BaseRt {

        [DataMember]
        public long? pRowID { get; set; }

        [DataMember]
        public string pRefNo { get; set; }
    }
}
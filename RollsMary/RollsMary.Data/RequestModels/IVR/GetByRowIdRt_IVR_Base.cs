using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.IVR {

    [DataContract]
    public class GetByRowIdRt_IVR : BaseRt {

        [DataMember]
        public long RowID { get; set; }
    }
}
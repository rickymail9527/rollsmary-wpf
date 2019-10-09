using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Base {

    [DataContract]
    public class GetByRowIdRt_Base : BaseRt {

        [DataMember]
        public long RowID { get; set; }
    }
}
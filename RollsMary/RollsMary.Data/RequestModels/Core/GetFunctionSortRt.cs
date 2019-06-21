using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class GetFunctionSortRt : BaseRt {

        [DataMember]
        public long pRowID { get; set; }
    }
}
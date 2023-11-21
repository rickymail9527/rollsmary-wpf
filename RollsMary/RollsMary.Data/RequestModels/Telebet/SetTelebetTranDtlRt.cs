using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetTranDtlRt : BaseRt {
        [DataMember]
        public GetTelebetTranDtlResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }
}

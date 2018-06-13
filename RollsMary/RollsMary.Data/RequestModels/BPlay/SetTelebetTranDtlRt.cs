using RollsMary.Data.DataContext.BPlayDataContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.BPlay {
    [DataContract]
    public class SetTelebetTranDtlRt : BaseRt {
        [DataMember]
        public GetTelebetTranDtlResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }
}
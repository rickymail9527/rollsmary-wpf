using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetTelebetTranRt : BaseRt {
        [DataMember]
        public GetTelebetTranLstResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }
}

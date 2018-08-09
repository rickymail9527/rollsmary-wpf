using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SetTelebetTranRt : BaseRt {
        [DataMember]
        public GetTelebetTranLstResult pData { get; set; }

        [DataMember]

        public long? pUpdateUserRid { get; set; }
    }
}
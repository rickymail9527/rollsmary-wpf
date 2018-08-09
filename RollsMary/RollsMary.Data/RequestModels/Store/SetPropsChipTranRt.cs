using RollsMary.Data.DataContext.StoreContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Store {
    [DataContract]
    public class SetPropsChipTranRt : BaseRt {

        [DataMember]
        public GetPropsChipTran_StoreResult pData { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }


    }
}
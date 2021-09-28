using RollsMary.Data.DataContext.TelebetContext;
using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Telebet {
    [DataContract]
    public class SetPropsChipTranRt : BaseRt {

        [DataMember]
        public GetPropsChipTranResult pData { get; set; }

        [DataMember]
        public long pUpdateBy { get; set; }


    }
}

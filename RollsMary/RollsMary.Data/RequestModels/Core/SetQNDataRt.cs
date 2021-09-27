using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class SetQNDataRt : BaseRt {

        [DataMember]
        public List<QNDataModel> pQNDataList { get; set; }
    }
}
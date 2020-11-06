using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Core {

    [DataContract]
    public class SetQRCodeRt : BaseRt {

        [DataMember]
        public List<SUNAppQRCodeDataModel> pRequestList { get; set; }
    }
}
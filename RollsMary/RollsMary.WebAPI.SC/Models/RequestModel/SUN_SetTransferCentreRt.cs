using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SC.Models.RequestModel
{

    [DataContract]
    public class SUN_SetTransferCentreRt : BaseRt
    {

        [DataMember]
        public string pLicense_Key { get; set; }

        [DataMember]
        public long pRequestID { get; set; }

        [DataMember]
        public List<SUNAppTransferModel> pTransferModel_FM { get; set; }
        [DataMember]
        public List<SUNAppTransferModel> pTransferModel_TO { get; set; }
        [DataMember]
        public List<SUN_SetTransferCentre_Preview> pTransferModel_Preview { get; set; }
    }
}

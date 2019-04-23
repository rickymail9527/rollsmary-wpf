using RollsMary.Data.DataContext.WebApiContext;
using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.Serialization;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Data.RequestModels.WebApi {

    [DataContract]
    public class EMI_SetUsrChipRollBackRt : BaseRt {
        [DataMember]
        public string pTxToken { get; set; }
    }
}

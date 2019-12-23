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
    public class EMI_SetUsrChipTranWithdrawRt : BaseRt {        
        [DataMember]
        public string pCardNo { get; set; }
        [DataMember]
        public decimal pAmount { get; set; }
        [DataMember]
        public string pCurrCode { get; set; }
        [DataMember]
        public string pTxToken { get; set; }
        [DataMember]
        public string pCompany { get; set; }
        [DataMember]
        public string pShop { get; set; }
    }
}

using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Share.Models {
    public class ApiWsOpPushNewTranForBidModel: ApiWsOpBaseModel {
        public ApiWsOpPushNewTranForBidModel() {

        }

        public string pGameSiteName { get; set; }
        public string pGunterLogin { get; set; }
        public string pGunterPassword { get; set; }
        public decimal pMultiplyPercentage { get; set; }
        public decimal pOccupiedPercentage { get; set; }
        public string pRefNo { get; set; }
    }
}

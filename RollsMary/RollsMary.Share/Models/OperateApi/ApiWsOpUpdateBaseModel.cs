using System;

namespace RollsMary.Share.Models {
    public class ApiWsOpUpdateBaseModel : ApiWsOpBaseModel {
        public string pRefNoOutside { get; set; }

        public int pSeqNo { get; set; }

        public DateTime pSettleDate { get; set; }

        public string pGunterID { get; set; }

        public string pGunterLogin { get; set; }

        public string pGunterPassword { get; set; }

        public int pGameSet { get; set; }

        public string pTableName { get; set; }
    }
}

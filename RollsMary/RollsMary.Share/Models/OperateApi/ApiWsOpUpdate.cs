using System;

namespace RollsMary.Share.Models {

    /// <summary>
    /// StartGame
    /// </summary>
    public class ApiWsOpStartGameModel : ApiWsOpUpdateBaseModel {
    }

    /// <summary>
    /// CancelGame
    /// </summary>
    public class ApiWsOpCancelGameModel : ApiWsOpUpdateBaseModel {
    }

    /// <summary>
    /// Settlement
    /// </summary>
    public class ApiWsOpSettlementModel : ApiWsOpUpdateBaseModel {

        public DateTime pSettleDate { get; set; }
    }

    /// <summary>
    /// AddCapital
    /// </summary>
    public class ApiWsOpAddCapitalModel : ApiWsOpUpdateBaseModel {

        public decimal pAddCapitalAmt { get; set; }
        public string pRemark { get; set; }
    }

    /// <summary>
    /// CloseGame
    /// </summary>
    public class ApiWsOpCloseGameModel : ApiWsOpUpdateBaseModel {

        public decimal pRolling { get; set; }

        public decimal pWinLoss { get; set; }
    }

    /// <summary>
    /// ChangeAllowTranForBid
    /// </summary>
    public class ApiWsOpChangeAllowTranForBidModel : ApiWsOpBaseModel {

        public string pRefNoOutside { get; set; }

        public bool pIsAllow { get; set; }
    }

    public class ApiWsOpUpdate {
    }

    public class ApiWsOpUpdModel : ApiWsOpUpdateBaseModel {

        public decimal pRolling { get; set; }

        public decimal pWinLoss { get; set; }
    }
}

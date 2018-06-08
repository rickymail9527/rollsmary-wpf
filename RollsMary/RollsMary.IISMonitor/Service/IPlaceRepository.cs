using RollsMary.IISMonitor.PlaceService;

namespace RollsMary.IISMonitor.Service {
    public interface IPlaceRepository {
        //void CallSCMZoneDayCutOff(int? pCompNo, string pCageCodeIn);

        SetCustWinLossRp SetCustWinLoss(SetCustWinLossRt pRt);

        SetRemarkRp SetRemark(SetRemarkRt pRt);

        SetCustWinLossStaffRp SetCustWinLossStaff(SetCustWinLossStaffRt pRt);

        string UpdateAgentTypeRatio(UpdateAgentTypeRatioRt pRt);

        SetQuickTranRequestWithLoginUsrRp SetQuickTranRequestWithLoginUsr(SetQuickTranRequestWithLoginUsrRt pRt);

        SetPlaceShiftRp SetPlaceShift(SetPlaceShiftRt pRt);

        SetPlaceQuitRollTranRp SetPlaceQuitRollTran(SetPlaceQuitRollTranRt pRt);
    }
}

using RollsMary.IISMonitorModel.CoreService;

namespace RollsMary.IISMonitorModel.Service {
    public interface ICoreRepository {
        SetSwitchCompShiftRp SetSwitchCompShift(SetSwitchCompShiftRt pRt);
    }
}

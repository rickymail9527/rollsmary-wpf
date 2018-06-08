using RollsMary.IISMonitor.CoreService;

namespace RollsMary.IISMonitor.Service {
    public interface ICoreRepository {
        SetSwitchCompShiftRp SetSwitchCompShift(SetSwitchCompShiftRt pRt);
    }
}

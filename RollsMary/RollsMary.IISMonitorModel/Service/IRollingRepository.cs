using RollsMary.IISMonitorModel.RollingService;

namespace RollsMary.IISMonitorModel.Service {
    public interface IRollingRepository {
        SetCounterRollingRp SetCounterRolling(SetCounterRollingRt pRt);

        ERollTranRecordInsertXMLRp ERollTranRecordInsertXML(ERollTranRecordInsertXMLRt pRt);

        SetCounterBalV3Rp SetCounterBalV3(SetCounterBalV3Rt pRt);

        SetCountbalDtlRp SetCounterBalDtl(SetCounterBalDtlRt pRt);

        SetBaseRp SetCounterBalAuditV2(SetCounterBalAuditV2Rt pRt);

        SetCounterRollingCheckOutRp SetCounterRollingCheckOut(SetCounterRollingCheckOutRt pRt);
    }
}

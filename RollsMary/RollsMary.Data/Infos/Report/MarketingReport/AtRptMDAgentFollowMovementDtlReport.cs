using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;

namespace RollsMary.Data.Infos.Report {
    public class AtRptMDAgentFollowMovementDtlReport : BaseActiveReport, IActiveReport {
        public AtRptMDAgentFollowMovementDtlReport(NameValueCollection valCollect) {
            __valCollect = valCollect;
            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            string pAgentFollowMovementRid = "-1";
            if (__valCollect["pAgentFollowMovementRid"] is string) pAgentFollowMovementRid = __valCollect["pAgentFollowMovementRid"].ToString();
            if (__valCollect["pUpdBy"] is string) pUpdBy = __valCollect["pUpdBy"].ToString();
            if (__valCollect["pLineGrp"] is string) pLineGrp = __valCollect["pLineGrp"].ToString();

            ReportInfo _info = new ReportInfo();

            Int64 _updBy = -1;
            if (!Int64.TryParse(pUpdBy, out _updBy))
                _updBy = -1;

            Int64 _agentFollowMovementRid = -1;
            if (!Int64.TryParse(pAgentFollowMovementRid, out _agentFollowMovementRid))
                _agentFollowMovementRid = -1;

            string _pOutExportPDFVersion = string.Empty;
            DateTime? _pOutExportPDFDate = null;
            string _pOutExportPDFByCName = string.Empty;

            AtRptMDAgentFollowMovementDtl rpMDAgentFollow = new AtRptMDAgentFollowMovementDtl();

            List<GetRptMDAgentFollowMovementDtlResult> _MDAgentFollowLst = _info.GetRptMDAgentFollowMovementDtl(_agentFollowMovementRid, _updBy, pLineGrp, ref _pOutExportPDFVersion, ref _pOutExportPDFDate, ref _pOutExportPDFByCName).ToList();

            rpMDAgentFollow.SetParam(_pOutExportPDFVersion, _pOutExportPDFDate == null ? null : (((DateTime)_pOutExportPDFDate).ToString(ConstantString.STR_DATEMINUTE)), _pOutExportPDFByCName);
            if (_MDAgentFollowLst.Count() > 0) {
                _MDAgentFollowLst.ForEach(s => s.wIsMainInCharge_org_Title = MDAgentFollowMainInChargeOptLst.Options.Where(w => w.Key == (s.wIsMainInCharge_org ?? ' ').ToString()).Select(r => r.Title).FirstOrDefault());
                _MDAgentFollowLst.ForEach(s => s.wAction_Title = MDAgentFollowEditTypeOptLst.Options.Where(w => w.Key == s.wAction.ToString()).Select(r => r.Title).FirstOrDefault());
                _MDAgentFollowLst.ForEach(s => s.wIsMainInCharge_Title = MDAgentFollowMainInChargeOptLst.Options.Where(w => w.Key == (s.wIsMainInCharge ?? ' ').ToString()).Select(r => r.Title).FirstOrDefault());
                rpMDAgentFollow.DataSource = _MDAgentFollowLst;

                rpMDAgentFollow.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOutExportPDFVersion", Value = _pOutExportPDFVersion, PromptUser = false });
                rpMDAgentFollow.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOutExportPDFDate", Value = _pOutExportPDFDate == null ? null : (((DateTime)_pOutExportPDFDate).ToString(ConstantString.STR_DATEMINUTE)), PromptUser = false });
                rpMDAgentFollow.Parameters.Add(new DataDynamics.ActiveReports.Parameter() { Key = "pOutExportPDFByCName", Value = _pOutExportPDFByCName, PromptUser = false });
                rpMDAgentFollow.Run(false);

                return ExportPDF(rpMDAgentFollow.Document);
            } else {
                return PrintNotRecord();
            }
        }
    }
}

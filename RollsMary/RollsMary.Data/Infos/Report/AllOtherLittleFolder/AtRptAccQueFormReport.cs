using System.Collections.Generic;
using System.Collections.Specialized;
using System.Linq;
using RollsMary.Share.Resources;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Data.ReportTemplate.ActiveReport;
using RollsMary.Share;
using RollsMary.Share.Global.Constants;
using System;
using RollsMary.Data.Helpers;
using RollsMary.Data.RequestModels.Report;
using System.Data.Linq;
using System.Windows.Media.Imaging;
using System.IO;

namespace RollsMary.Data.Infos.Report {

    public class AtRptAccQueFormReport : BaseActiveReport, IActiveReport {
        private string _agentCodeIn = string.Empty;

        public AtRptAccQueFormReport(NameValueCollection valCollect) {
            __valCollect = valCollect;

            base.InitParam();
        }

        public byte[] ExportPDFReport() {
            if (__valCollect["pAgentCodeIn"] is string)
                _agentCodeIn = __valCollect["pAgentCodeIn"].ToString();

            var _info = new ReportInfo();
            GetRptAccQueFormDataResult _AccQueFormLst = _info.GetRptAccQueForm(_agentCodeIn);
            AtRptQuestionnaireForm rptAccQueForm = new AtRptQuestionnaireForm();


            rptAccQueForm.DataSource = _AccQueFormLst;
            rptAccQueForm.SetParam(_AccQueFormLst);

            rptAccQueForm.Run(false);
            return ExportPDF(rptAccQueForm.Document);
        }
        
    }
}
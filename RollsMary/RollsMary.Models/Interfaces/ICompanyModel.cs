using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {

    public interface ICompanyModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {

        Task<GetCompanyLstRp> GetCompanyLst(CompanyRt rt);
    }
}
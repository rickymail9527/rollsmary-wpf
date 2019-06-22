using RollsMary.Ops.Tw.Models.RollexSvc;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Ops.Tw.Models {

    public interface IAccountModel : INotifyPropertyChanged, GalaSoft.MvvmLight.ICleanup {

        Task<LoginRp> UserLoginAsync(UserLoginRt rt);

        void Logout();
    }
}
namespace RollsMary.Master.Model {
    public class FunctionRowItemExtModel : FunctionRowItemModel {
        #region RoleFunctionItemViewModel

        private bool _IsFromDb;

        public bool IsFromDb {
            get { return _IsFromDb; }
            set { Set(() => IsFromDb, ref _IsFromDb, value); }
        }

        private bool _IsDelete = false;

        public bool IsDelete {
            get { return _IsDelete; }
            set { Set(() => IsDelete, ref _IsDelete, value); }
        }

        public long wRoleRid { get; set; }

        public int? wCompNo { get; set; }
        public string wCageCodeIn { get; set; }
        public string wRoleCd { get; set; }

        #endregion

    }
}

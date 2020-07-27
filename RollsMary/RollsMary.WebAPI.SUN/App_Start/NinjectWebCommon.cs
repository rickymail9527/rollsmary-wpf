using FluentValidation;
using Microsoft.Web.Infrastructure.DynamicModuleHelper;
using Ninject;
using Ninject.Web.Common;
using Ninject.Web.Common.WebHost;
using RollsMary.WebAPI.SUN.DomainService.AccountApplication;
using RollsMary.WebAPI.SUN.DomainService.Agent;
using RollsMary.WebAPI.SUN.DomainService.AgentApplication;
using RollsMary.WebAPI.SUN.DomainService.AgentMD;
using RollsMary.WebAPI.SUN.DomainService.CreditApplication;
using RollsMary.WebAPI.SUN.DomainService.CreditControl;
using RollsMary.WebAPI.SUN.DomainService.NonStandardLossNotice;
using RollsMary.WebAPI.SUN.DomainService.OptionList;
using RollsMary.WebAPI.SUN.DomainService.PenaltyApplication;
using RollsMary.WebAPI.SUN.DomainService.PointApplication;
using RollsMary.WebAPI.SUN.DomainService.ReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.DomainService.RollsMaryDoc;
using RollsMary.WebAPI.SUN.DomainService.ShareApplication;
using RollsMary.WebAPI.SUN.DomainService.SpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AgentApplication;
using RollsMary.WebAPI.SUN.Models.ApiAccountApplication;
using RollsMary.WebAPI.SUN.Models.ApiAgent;
using RollsMary.WebAPI.SUN.Models.ApiAgentMD;
using RollsMary.WebAPI.SUN.Models.ApiCreditApplication;
using RollsMary.WebAPI.SUN.Models.ApiCreditControl;
using RollsMary.WebAPI.SUN.Models.ApiGeneral;
using RollsMary.WebAPI.SUN.Models.ApiNonStandardLossNotice;
using RollsMary.WebAPI.SUN.Models.ApiPenaltyApplication;
using RollsMary.WebAPI.SUN.Models.ApiPointApplication;
using RollsMary.WebAPI.SUN.Models.ApiReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Models.ApiShareApplication;
using RollsMary.WebAPI.SUN.Models.ApiSpecificCommissionApplication;
using RollsMary.WebAPI.SUN.Models.AutoMapper;
using RollsMary.WebAPI.SUN.Validator.AccountApplication;
using RollsMary.WebAPI.SUN.Validator.Agent;
using RollsMary.WebAPI.SUN.Validator.AgentApplication;
using RollsMary.WebAPI.SUN.Validator.AgentMD;
using RollsMary.WebAPI.SUN.Validator.CreditApplication;
using RollsMary.WebAPI.SUN.Validator.CreditControl;
using RollsMary.WebAPI.SUN.Validator.General;
using RollsMary.WebAPI.SUN.Validator.NonStandardLossNotice;
using RollsMary.WebAPI.SUN.Validator.PenaltyApplication;
using RollsMary.WebAPI.SUN.Validator.PointApplication;
using RollsMary.WebAPI.SUN.Validator.ReturnedCommissionApplication;
using RollsMary.WebAPI.SUN.Validator.ShareApplication;
using RollsMary.WebAPI.SUN.Validator.SpecificCommissionApplication;
using System;
using System.Web;

[assembly: WebActivatorEx.PreApplicationStartMethod(typeof(RollsMary.WebAPI.SUN.App_Start.NinjectWebCommon), "Start")]
[assembly: WebActivatorEx.ApplicationShutdownMethodAttribute(typeof(RollsMary.WebAPI.SUN.App_Start.NinjectWebCommon), "Stop")]
namespace RollsMary.WebAPI.SUN.App_Start {

    public static class NinjectWebCommon {
        private static readonly Bootstrapper bootstrapper = new Bootstrapper();

        /// <summary>
        /// Starts the application
        /// </summary>
        public static void Start() {
            DynamicModuleUtility.RegisterModule(typeof(OnePerRequestHttpModule));
            DynamicModuleUtility.RegisterModule(typeof(NinjectHttpModule));
            bootstrapper.Initialize(CreateKernel);
        }

        /// <summary>
        /// Stops the application.
        /// </summary>
        public static void Stop() {
            bootstrapper.ShutDown();
        }

        /// <summary>
        /// Creates the kernel that will manage your application.
        /// </summary>
        /// <returns>The created kernel.</returns>
        private static IKernel CreateKernel() {
            var kernel = new StandardKernel();
            try {
                kernel.Bind<Func<IKernel>>().ToMethod(ctx => () => new Bootstrapper().Kernel);
                kernel.Bind<IHttpModule>().To<HttpApplicationInitializationHttpModule>();

                RegisterServices(kernel);
                return kernel;
            } catch {
                kernel.Dispose();
                throw;
            }
        }

        /// <summary>
        /// Load your modules or register your services here!
        /// </summary>
        /// <param name="kernel">The kernel.</param>
        private static void RegisterServices(IKernel kernel) {
            kernel.Bind<IAutoMapper>().To<AutoMapperBase>().InSingletonScope();
            kernel.Bind<IOptionListService>().To<OptionListService>().InRequestScope();
            kernel.Bind<IAgentMDRepository>().To<AgentMDRepository>().InRequestScope();
            kernel.Bind<IAgentMDService>().To<AgentMDService>().InRequestScope();
            kernel.Bind<ICreditControlRepository>().To<CreditControlRepository>().InRequestScope();
            kernel.Bind<ICreditControlService>().To<CreditControlService>().InRequestScope();

            kernel.Bind<IAgentApplicationRepository>().To<AgentApplicationRepository>().InRequestScope();
            kernel.Bind<IAgentApplicationService>().To<AgentApplicationService>().InRequestScope();
            kernel.Bind<IAccountApplicationRepository>().To<AccountApplicationRepository>().InRequestScope();
            kernel.Bind<IAccountApplicationService>().To<AccountApplicationService>().InRequestScope();
            kernel.Bind<ICreditApplicationRepository>().To<CreditApplicationRepository>().InRequestScope();
            kernel.Bind<ICreditApplicationService>().To<CreditApplicationService>().InRequestScope();
            kernel.Bind<IPenaltyApplicationRepository>().To<PenaltyApplicationRepository>().InRequestScope();
            kernel.Bind<IPenaltyApplicationService>().To<PenaltyApplicationService>().InRequestScope();
            kernel.Bind<IPointApplicationRepository>().To<PointApplicationRepository>().InRequestScope();
            kernel.Bind<IPointApplicationService>().To<PointApplicationService>().InRequestScope();
            kernel.Bind<ISpecificCommissionApplicationRepository>().To<SpecificCommissionApplicationRepository>().InRequestScope();
            kernel.Bind<ISpecificCommissionApplicationService>().To<SpecificCommissionApplicationService>().InRequestScope();
            kernel.Bind<IShareApplicationRepository>().To<ShareApplicationRepository>().InRequestScope();
            kernel.Bind<IShareApplicationService>().To<ShareApplicationService>().InRequestScope();
            kernel.Bind<IReturnedCommissionApplicationRepository>().To<ReturnedCommissionApplicationRepository>().InRequestScope();
            kernel.Bind<IReturnedCommissionApplicationService>().To<ReturnedCommissionApplicationService>().InRequestScope();
            kernel.Bind<ICountryOptionRepository>().To<CountryOptionRepository>().InRequestScope();
            kernel.Bind<IAgentRepository>().To<AgentRepository>().InRequestScope();
            kernel.Bind<IAgentService>().To<AgentService>().InRequestScope();
            kernel.Bind<IDocumentRepository>().To<DocumentRepository>().InRequestScope();
            kernel.Bind<IDocumentService>().To<DocumentService>().InRequestScope();
            kernel.Bind<INonStandardLossNoticeRepository>().To<NonStandardLossNoticeRepository>().InRequestScope();
            kernel.Bind<INonStandardLossNoticeService>().To<NonStandardLossNoticeService>().InRequestScope();

            kernel.Bind<IValidator<GetAgentApplicationTotalByStatusRt>>().To<GetAgentApplicationTotalByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentApplicationListByStatusRt>>().To<GetAgentApplicationListByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAgentApplicationCancelledRt>>().To<SetAgentApplicationCancelledRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAgentApplicationResubmittedRt>>().To<SetAgentApplicationResubmittedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentApplicationRt>>().To<GetAgentApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentLatestAgentApplicationRt>>().To<GetAgentLatestAgentApplicationRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetAccountApplicationCreatedRt>>().To<SetAccountApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAccountApplicationRt>>().To<SetAccountApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAccountApplicationExaminedRt>>().To<SetAccountApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAccountApplicationResubmittedRt>>().To<SetAccountApplicationResubmittedRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetCreditApplicationCreatedRt>>().To<SetCreditApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditApplicationRt>>().To<SetCreditApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditApplicationExaminedRt>>().To<SetCreditApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditApplicationCancelledRt>>().To<SetCreditApplicationCancelledRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditApplicationResubmittedRt>>().To<SetCreditApplicationResubmittedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditApplicationTotalByStatusRt>>().To<GetCreditApplicationTotalByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditApplicationListByStatusRt>>().To<GetCreditApplicationListByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditApplicationRt>>().To<GetCreditApplicationRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetPenaltyApplicationCreatedRt>>().To<SetPenaltyApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPenaltyApplicationRt>>().To<SetPenaltyApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPenaltyApplicationExaminedRt>>().To<SetPenaltyApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPenaltyApplicationResubmittedRt>>().To<SetPenaltyApplicationResubmittedRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetPointApplicationCreatedRt>>().To<SetPointApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPointApplicationRt>>().To<SetPointApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPointApplicationExaminedRt>>().To<SetPointApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetPointApplicationResubmittedRt>>().To<SetPointApplicationResubmittedRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetReturnedCommissionApplicationCreatedRt>>().To<SetReturnedCommissionApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetReturnedCommissionApplicationRt>>().To<SetReturnedCommissionApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetReturnedCommissionApplicationExaminedRt>>().To<SetReturnedCommissionApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetReturnedCommissionApplicationResubmittedRt>>().To<SetReturnedCommissionApplicationResubmittedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetReturnedCommissionAndPenaltyApplicationPreloadDataRt>>().To<GetReturnedCommissionAndPenaltyApplicationPreloadDataRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetShareApplicationCreatedRt>>().To<SetShareApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetShareApplicationRt>>().To<SetShareApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetShareApplicationExaminedRt>>().To<SetShareApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetShareApplicationResubmittedRt>>().To<SetShareApplicationResubmittedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetShareApplicationPreloadDataRt>>().To<GetShareApplicationPreloadDataRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetSpecificCommissionApplicationCreatedRt>>().To<SetSpecificCommissionApplicationCreatedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetSpecificCommissionApplicationRt>>().To<SetSpecificCommissionApplicationRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetSpecificCommissionApplicationExaminedRt>>().To<SetSpecificCommissionApplicationExaminedRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetSpecificCommissionApplicationResubmittedRt>>().To<SetSpecificCommissionApplicationResubmittedRtValidator>().InRequestScope();

            kernel.Bind<IValidator<SetAgentOtherContactsListRt>>().To<SetAgentOtherContactsListRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAgentOtherContacts>>().To<SetAgentOtherContactsValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDCompInfoRt>>().To<SetEAgentMDBaseValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDCompInfo>>().To<SetEAgentMDCompInfoValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDCompTel>>().To<SetEAgentMDTelBaseValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDOtherInfoRt>>().To<SetEAgentMDBaseValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDOtherInfo>>().To<SetEAgentMDOtherInfoValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDInfoBase>>().To<SetEAgentMDInfoBaseValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDTelRt>>().To<SetEAgentMDBaseValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDTel>>().To<SetEAgentMDTelValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentOtherContactsListRt>>().To<GetAgentOtherContactsListRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetEAgentMDLstRt>>().To<GetEAgentMDLstRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetEAgentMDRelatedInfoRt>>().To<GetEAgentMDRelatedInfoRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetEAgentMDInfoRt>>().To<GetEAgentMDInfoRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetEAgentMDTelListRt>>().To<GetEAgentMDTelRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetOptionListRt>>().To<GetOptionListRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetOptionListByAgentCodeInRt>>().To<GetOptionListByAgentCodeInRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetEAgentMDLoyaltyRatingRt>>().To<SetEAgentMDLoyaltyRatingRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentRt>>().To<GetAgentRtValidator>().InRequestScope();
            kernel.Bind<IValidator<Models.ApiAgent.SetDocumentsRt>>().To<Validator.Agent.SetDocumentsRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAgentDocumentsRt>>().To<SetAgentDocumentsRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetAgentMDCompDocumentsRt>>().To<SetGeneralDocumentsRtValidator>().InRequestScope();
            kernel.Bind<IValidator<Models.ApiAgent.GetAgentDocumentListRt>>().To<Validator.Agent.GetAgentDocumentListRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentMDCompDocumentListRt>>().To<GetGeneralDocumentListRtValidator>().InRequestScope();
            kernel.Bind<IValidator<DownloadDocumentRt>>().To<DownloadDocumentRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetNonStandardLossNoticeRt>>().To<SetNonStandardLossNoticeRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetNonStandardLossNotice>>().To<SetNonStandardLossNoticeValidator>().InRequestScope();
            kernel.Bind<IValidator<GetNonStandardLossNoticeTotalByStatusRt>>().To<GetNonStandardLossNoticeTotalByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetNonStandardLossNoticeListByStatusRt>>().To<GetNonStandardLossNoticeListByStatusRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetNonStandardLossNoticeRt>>().To<GetNonStandardLossNoticeRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetAgentCreditHistoryRt>>().To<GetAgentCreditHistoryRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditControlContactPastResponseRt>>().To<GetCreditControlContactPastResponseRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditControlContactPastSolutionRt>>().To<GetCreditControlContactPastSolutionRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditControlRt>>().To<GetCreditControlRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditControlAssetByAgentCodeInRt>>().To<GetCreditControlAssetByAgentCodeInRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditControlRt>>().To<SetCreditControlRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditControlAssetRt>>().To<SetCreditControlAssetRtValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditControl>>().To<SetCreditControlValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditControlAsset>>().To<SetCreditControlAssetValidator>().InRequestScope();
            kernel.Bind<IValidator<SetCreditControlCompDocumentsRt>>().To<SetGeneralDocumentsRtValidator>().InRequestScope();
            kernel.Bind<IValidator<GetCreditControlAgentDocumentRt>>().To<GetCreditControlAgentDocumentRtValidator>().InRequestScope();
        }
    }
}

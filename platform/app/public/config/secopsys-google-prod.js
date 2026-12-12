/** @type {AppTypes.Config} */
// @ts-ignore
window.config = {
    whiteLabeling: {
    createLogoComponentFn: function(React) {
      return React.createElement('img', {
          src: './assets/secopsys_logo.png',
          className: 'w-32 h-8',
          alt: 'SecopSys Logo',
        });
    },
  },
  showPatientInfo: "visibleReadOnly",
  investigationalUseDialog: {
    option: "never"
  },
  routerBasename: null,
  enableGoogleCloudAdapter: false,
  // below flag is for performance reasons, but it might not work for all servers
  showWarningMessageForCrossOrigin: true,
  showCPUFallbackMessage: true,
  showLoadingIndicator: true,
  strictZSpacingForVolumeViewport: true,
  // This is an array, but we'll only use the first entry for now
  // oidc: [
  //   {
  //     // ~ REQUIRED
  //     // Authorization Server URL
  //     authority: 'https://accounts.google.com',
  //     client_id: '6194423968-h27rp9e6qnck95j3sef3dpbk6n7culp0.apps.googleusercontent.com',
  //     redirect_uri: '/callback',
  //     response_type: 'id_token token',
  //     scope:
  //       'email profile openid https://www.googleapis.com/auth/cloudplatformprojects.readonly https://www.googleapis.com/auth/cloud-healthcare', // email profile openid
  //     // ~ OPTIONAL
  //     post_logout_redirect_uri: '/logout-redirect.html',
  //     revoke_uri: 'https://accounts.google.com/o/oauth2/revoke?token=',
  //     automaticSilentRenew: true,
  //     revokeAccessTokenOnSignout: true,
  //   },
  // ],
  extensions: [],
  modes: [],
  showStudyList: false,
  // filterQueryParam: false,
  defaultDataSourceName: 'dicomweb',
  dataSources: [
    {
      namespace: '@ohif/extension-default.dataSourcesModule.dicomweb',
      sourceName: 'dicomweb',
      configuration: {
        friendlyName: 'dcmjs DICOMWeb Server',
        name: 'GCP',
        // Read-only DICOMweb through the backend proxy (/api/dicomweb), which
        // forwards to the Healthcare API store studies-prod and only serves the study
        // named in the viewer ticket the backend puts in ?token=.
        wadoUriRoot:
          'https://backend-6194423968.us-east4.run.app/api/dicomweb',
        qidoRoot:
          'https://backend-6194423968.us-east4.run.app/api/dicomweb',
        wadoRoot:
          'https://backend-6194423968.us-east4.run.app/api/dicomweb',
        qidoSupportsIncludeField: true,
        imageRendering: 'wadors',
        thumbnailRendering: 'wadors',
        enableStudyLazyLoad: true,
        supportsFuzzyMatching: true,
        supportsWildcard: false,
        dicomUploadEnabled: false,
        omitQuotationForMultipartRequest: true,
      },
    },
    {
      namespace: '@ohif/extension-default.dataSourcesModule.dicomjson',
      sourceName: 'dicomjson',
      configuration: {
        friendlyName: 'dicom json',
        name: 'json',
      },
    },
    {
      namespace: '@ohif/extension-default.dataSourcesModule.dicomlocal',
      sourceName: 'dicomlocal',
      configuration: {
        friendlyName: 'dicom local',
      },
    },
  ],
};

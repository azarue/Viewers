import { getStoredToken, updateAuthServiceAndCleanUrl } from './updateAuthServiceAndCleanUrl';

const STUDY = '1.2.840.1';
const OTHER_STUDY = '1.2.840.2';

function authService() {
  let implementation = null;
  return {
    setServiceImplementation: impl => {
      implementation = impl;
    },
    header: () => implementation?.getAuthorizationHeader(),
  };
}

describe('updateAuthServiceAndCleanUrl', () => {
  beforeEach(() => {
    window.sessionStorage.clear();
    window.history.replaceState(null, '', `/viewer?StudyInstanceUIDs=${STUDY}&token=t1`);
  });

  it('uses the token, strips it from the address bar and keeps it for a reload of this study', () => {
    const service = authService();
    updateAuthServiceAndCleanUrl('t1', { search: window.location.search }, service);

    expect(service.header()).toEqual({ Authorization: 'Bearer t1' });
    expect(window.location.search).toBe(`?StudyInstanceUIDs=${STUDY}`);
    // After a reload the URL has no token: the kept one is found.
    expect(getStoredToken({ search: window.location.search })).toBe('t1');
  });

  it('does not hand one study the token of another', () => {
    updateAuthServiceAndCleanUrl('t1', { search: window.location.search }, authService());
    expect(getStoredToken({ search: `?StudyInstanceUIDs=${OTHER_STUDY}` })).toBeNull();
    expect(getStoredToken({ search: '' })).toBeNull();
  });

  it('a newer token for the same study replaces the kept one', () => {
    updateAuthServiceAndCleanUrl('t1', { search: window.location.search }, authService());
    window.history.replaceState(null, '', `/viewer?StudyInstanceUIDs=${STUDY}&token=t2`);
    updateAuthServiceAndCleanUrl('t2', { search: window.location.search }, authService());
    expect(getStoredToken({ search: `?StudyInstanceUIDs=${STUDY}` })).toBe('t2');
  });

  it('does nothing without a token', () => {
    const service = authService();
    updateAuthServiceAndCleanUrl('', { search: window.location.search }, service);
    expect(service.header()).toBeUndefined();
    expect(window.sessionStorage.length).toBe(0);
  });
});

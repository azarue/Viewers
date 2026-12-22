// The token is read once from ?token= and then removed from the address bar,
// so a reload would lose it. It is kept in this tab's sessionStorage (one tab
// only, survives a reload, gone when the tab closes), under the studies it was
// issued for, and used again when the URL has no token.
const STORED_TOKEN_PREFIX = 'ohif-token:';

function storedTokenKey(search: string): string | null {
  for (const [key, value] of new URLSearchParams(search)) {
    if (key.toLowerCase() === 'studyinstanceuids' && value) {
      return STORED_TOKEN_PREFIX + value;
    }
  }
  return null;
}

/**
 * The token kept for this tab and these studies by updateAuthServiceAndCleanUrl, or null.
 * @param location - The location object from the router.
 */
export function getStoredToken(location: { search: string }): string | null {
  const key = storedTokenKey(location.search);
  try {
    return key ? window.sessionStorage.getItem(key) : null;
  } catch {
    return null; // storage disabled
  }
}

/**
 * Updates the user authentication service with the provided token and cleans the token from the URL.
 * @param token - The token to set in the user authentication service.
 * @param location - The location object from the router.
 * @param userAuthenticationService - The user authentication service instance.
 */
export function updateAuthServiceAndCleanUrl(
  token: string,
  location: any,
  userAuthenticationService: any
): void {
  if (!token) {
    return;
  }

  // if a token is passed in, set the userAuthenticationService to use it
  // for the Authorization header for all requests
  userAuthenticationService.setServiceImplementation({
    getAuthorizationHeader: () => ({
      Authorization: 'Bearer ' + token,
    }),
  });

  const key = storedTokenKey(location.search);
  try {
    if (key) {
      window.sessionStorage.setItem(key, token);
    }
  } catch {
    // storage disabled or full: the token still works until the tab reloads
  }

  // Create a URL object with the current location
  const urlObj = new URL(window.location.origin + window.location.pathname + location.search);

  // Remove the token from the URL object
  urlObj.searchParams.delete('token');
  const cleanUrl = urlObj.toString();

  // Update the browser's history without the token
  if (window.history && window.history.replaceState) {
    window.history.replaceState(null, '', cleanUrl);
  }
}

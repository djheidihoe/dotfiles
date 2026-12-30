# HTTP status codes — one per line: CODE  NAME  [METHODS]  DESCRIPTION

100  Continue                         [Any]  Headers received; the client should go ahead and send the body.
101  Switching Protocols              [Any]  Server agrees to switch protocol per the Upgrade header (e.g. WebSocket).
102  Processing                       [DAV]  Server has accepted the request and is still working on it.
103  Early Hints                      [Any]  Preliminary headers (e.g. Link preload) sent before the final response.
200  OK                               [Any]  Standard response for a successful request.
201  Created                          [POST,PUT]  Request fulfilled and a new resource was created (see Location).
202  Accepted                         [Any]  Request accepted for processing, but processing is not finished.
203  Non-Authoritative Information    [Any]  Payload was modified by a transforming proxy, not straight from origin.
204  No Content                       [Any]  Request succeeded; there is no body to return.
205  Reset Content                    [Any]  Request succeeded; client should reset the document view (e.g. clear a form).
206  Partial Content                  [GET]  Only part of the resource is returned, per the Range header.
207  Multi-Status                     [DAV]  XML body carries separate status codes for several operations.
208  Already Reported                 [DAV]  Members of a DAV binding were already listed earlier in the response.
226  IM Used                          [GET]  Response is the result of instance manipulations applied to the resource.
300  Multiple Choices                 [Any]  Several representations exist; client or user should pick one.
301  Moved Permanently                [Any]  Resource has a new permanent URL; clients may switch POST to GET.
302  Found                            [Any]  Temporary redirect; clients may switch POST to GET.
303  See Other                        [Any]  Fetch the result at another URL with GET (typical after a POST).
304  Not Modified                     [GET,HEAD]  Cached copy is still valid (conditional request matched).
305  Use Proxy                        [Any]  Deprecated. Resource must be accessed through a proxy.
307  Temporary Redirect               [Any]  Temporary redirect; method and body must stay the same.
308  Permanent Redirect               [Any]  Permanent redirect; method and body must stay the same.
400  Bad Request                      [Any]  Malformed request: bad syntax, invalid framing or parameters.
401  Unauthorized                     [Any]  Not authenticated: credentials missing or invalid (see WWW-Authenticate).
402  Payment Required                 [Any]  Reserved; used by some APIs for billing or quota problems.
403  Forbidden                        [Any]  Authenticated (or not) but not allowed; re-authenticating will not help.
404  Not Found                        [Any]  No resource exists at this URL (or the server will not admit it does).
405  Method Not Allowed               [Any]  Method not supported for this resource (see Allow header).
406  Not Acceptable                   [Any]  Nothing matches the Accept-* headers the client sent.
407  Proxy Authentication Required    [Any]  Client must authenticate with the proxy first.
408  Request Timeout                  [Any]  Server gave up waiting for the client to finish the request.
409  Conflict                         [PUT,POST]  Request conflicts with the current state of the resource (e.g. edit clash).
410  Gone                             [Any]  Resource was here but is permanently removed, with no forwarding address.
411  Length Required                  [POST,PUT]  Content-Length header is required.
412  Precondition Failed              [Any]  An If-* precondition header evaluated to false.
413  Content Too Large                [POST,PUT]  Request body is bigger than the server will accept.
414  URI Too Long                     [Any]  Request URL is longer than the server will process.
415  Unsupported Media Type           [POST,PUT]  Body format (Content-Type) is not supported.
416  Range Not Satisfiable            [GET]  Requested Range lies outside the resource.
417  Expectation Failed               [Any]  Server cannot meet the Expect header.
418  I'm a teapot                     [BREW]  April Fools' code from RFC 2324 (HTCPCP): refuses to brew coffee because it is a teapot.
421  Misdirected Request              [Any]  Request reached a server that cannot answer for this host/scheme.
422  Unprocessable Content            [POST,PUT]  Syntax is fine but the content is semantically invalid (validation errors).
423  Locked                           [DAV]  Resource is locked.
424  Failed Dependency                [DAV]  Failed because an operation it depended on failed.
425  Too Early                        [Any]  Server will not risk processing a request that might be replayed (TLS early data).
426  Upgrade Required                 [Any]  Client must switch to another protocol (see Upgrade header).
428  Precondition Required            [Any]  Server requires a conditional request (e.g. If-Match) to avoid lost updates.
429  Too Many Requests                [Any]  Rate limited; see Retry-After.
431  Request Header Fields Too Large  [Any]  Headers, or one header, are too large.
451  Unavailable For Legal Reasons    [Any]  Access denied for legal reasons (e.g. censorship, court order).
500  Internal Server Error            [Any]  Generic server-side failure.
501  Not Implemented                  [Any]  Server does not support the functionality (e.g. unknown method).
502  Bad Gateway                      [Any]  Gateway/proxy got an invalid response from upstream.
503  Service Unavailable              [Any]  Server overloaded or down for maintenance; see Retry-After.
504  Gateway Timeout                  [Any]  Gateway/proxy did not get a response from upstream in time.
505  HTTP Version Not Supported       [Any]  HTTP version of the request is not supported.
506  Variant Also Negotiates          [Any]  Content negotiation configuration error on the server.
507  Insufficient Storage             [DAV]  Server cannot store what is needed to complete the request.
508  Loop Detected                    [DAV]  Infinite loop found while processing the request.
510  Not Extended                     [Any]  Obsolete. Further extensions to the request are required.
511  Network Authentication Required  [Any]  Log in to the network first (captive portal).

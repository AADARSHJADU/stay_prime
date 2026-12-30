# Socket.IO integration

Connect to the backend origin (not `/api/v1`) with Socket.IO, for example using handshake auth `{token: "<JWT>"}`. The server also accepts a bearer Authorization handshake header. The backend permits anonymous socket connections; missing/invalid tokens are treated as guests, who cannot join enquiry rooms. A successful socket connection alone is not proof of authenticated identity.

After opening an enquiry, emit `join_enquiry` with `{ "enquiryId": 12 }`; the backend checks that the socket user is a participant. On leaving emit `leave_enquiry` with the same object. Receive `new_message` while in the room. `new_enquiry` targets the landlord's user room when a new enquiry is created. `user_status` reports online/offline information; `check_user_status` accepts `{userId}` and a callback. `ping` receives `pong`.

Clients should reload conversations/messages via authenticated REST when reconnecting: sockets are not a durable message queue. The web client listens for `enquiry_status_updated`, but the inspected status controller does not emit that event; refresh status through REST rather than relying on that socket event. Do not assume push notifications or mobile background delivery is guaranteed without device-level testing.

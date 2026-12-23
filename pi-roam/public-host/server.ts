// Adds PI_ROAM_PUBLIC_HOST to the host names Pi Roam's HTTP server answers.
import { defineFacet } from "@earendil-works/pi-roam/v1";
import { Http } from "@earendil-works/pi-roam/v1/server";

const name = process.env.PI_ROAM_PUBLIC_HOST;

export default defineFacet((_host, self) => {
	if (name) self.contribute(Http, { hosts: [name] });
});

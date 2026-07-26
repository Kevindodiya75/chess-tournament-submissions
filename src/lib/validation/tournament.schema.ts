import { z } from 'zod';

export const tournamentSchema = z.object({
	name: z.string().trim().min(2, 'Name must be at least 2 characters').max(100, 'Name is too long'),
	description: z.string().trim().max(500, 'Description is too long').optional().or(z.literal('')),
	totalRounds: z.coerce
		.number({ message: 'Total rounds must be a number' })
		.int('Total rounds must be a whole number')
		.min(1, 'A tournament needs at least 1 round')
		.max(30, 'That many rounds is unusual — double check it')
});

export type TournamentFormData = z.infer<typeof tournamentSchema>;

// totalRounds is fixed at creation and never resubmitted on edit —
// separate schema instead of reusing tournamentSchema with an optional field,
// so "not provided" can't be confused with "provided as undefined".
export const tournamentUpdateSchema = tournamentSchema.omit({ totalRounds: true });
export type TournamentUpdateFormData = z.infer<typeof tournamentUpdateSchema>;
